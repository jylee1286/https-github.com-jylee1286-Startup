//
//  ScreenTimeService.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation
import CloudKit

/// Service for ScreenTime-related CloudKit operations
class ScreenTimeService {
    private let cloudKit = CloudKitManager.shared
    private let userService = UserService()

    // MARK: - Create/Update Screen Time
    /// Creates or updates a screen time record for an app
    /// TODO: Add authentication to ensure user can only modify their own screen time
    func setScreenTime(
        userID: String,
        appName: String,
        limitMinutes: Int,
        timeUsedMinutes: Int,
        date: Date = Date()
    ) async throws -> ZFScreenTime {
        // Check if record exists for today
        if let existingRecord = try? await fetchScreenTime(userID: userID, appName: appName, date: date) {
            // Update existing record
            var updated = existingRecord
            updated.limitMinutes = limitMinutes
            updated.timeUsedMinutes = timeUsedMinutes
            return try await updateScreenTime(updated)
        } else {
            // Create new record
            let user = try await userService.fetchUser(byIdentifier: userID)
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

            let screenTime = ZFScreenTime(
                userRef: userRef,
                appName: appName,
                limitMinutes: limitMinutes,
                timeUsedMinutes: timeUsedMinutes,
                date: date
            )

            let record = screenTime.toCKRecord()
            let savedRecord = try await cloudKit.save(record: record, to: .private)

            return ZFScreenTime(from: savedRecord)
        }
    }

    // MARK: - Fetch Screen Time
    /// Fetches screen time for a specific app on a specific date
    func fetchScreenTime(userID: String, appName: String, date: Date) async throws -> ZFScreenTime? {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        let predicate = NSPredicate(
            format: "userRef == %@ AND appName == %@ AND date >= %@ AND date < %@",
            userRef,
            appName,
            startOfDay as NSDate,
            endOfDay as NSDate
        )

        let records = try await cloudKit.query(
            recordType: RecordType.screenTime,
            predicate: predicate,
            resultsLimit: 1,
            from: .private
        )

        return records.first.map { ZFScreenTime(from: $0) }
    }

    /// Fetches all screen time records for a user on a specific date
    func fetchScreenTimeForDate(userID: String, date: Date) async throws -> [ZFScreenTime] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        let predicate = NSPredicate(
            format: "userRef == %@ AND date >= %@ AND date < %@",
            userRef,
            startOfDay as NSDate,
            endOfDay as NSDate
        )

        let sortDescriptor = NSSortDescriptor(key: "appName", ascending: true)

        let records = try await cloudKit.query(
            recordType: RecordType.screenTime,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            from: .private
        )

        return records.map { ZFScreenTime(from: $0) }
    }

    /// Fetches screen time history for a date range
    func fetchScreenTimeHistory(
        userID: String,
        startDate: Date,
        endDate: Date
    ) async throws -> [ZFScreenTime] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let predicate = NSPredicate(
            format: "userRef == %@ AND date >= %@ AND date <= %@",
            userRef,
            startDate as NSDate,
            endDate as NSDate
        )

        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)

        let records = try await cloudKit.query(
            recordType: RecordType.screenTime,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            from: .private
        )

        return records.map { ZFScreenTime(from: $0) }
    }

    /// Fetches screen time for a specific app over a date range
    func fetchAppScreenTimeHistory(
        userID: String,
        appName: String,
        startDate: Date,
        endDate: Date
    ) async throws -> [ZFScreenTime] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let predicate = NSPredicate(
            format: "userRef == %@ AND appName == %@ AND date >= %@ AND date <= %@",
            userRef,
            appName,
            startDate as NSDate,
            endDate as NSDate
        )

        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)

        let records = try await cloudKit.query(
            recordType: RecordType.screenTime,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            from: .private
        )

        return records.map { ZFScreenTime(from: $0) }
    }

    // MARK: - Update Screen Time
    /// Updates an existing screen time record
    func updateScreenTime(_ screenTime: ZFScreenTime) async throws -> ZFScreenTime {
        let record = screenTime.toCKRecord()
        let savedRecord = try await cloudKit.save(record: record, to: .private)
        return ZFScreenTime(from: savedRecord)
    }

    /// Updates time used for an app
    func updateTimeUsed(userID: String, appName: String, timeUsedMinutes: Int, date: Date = Date()) async throws -> ZFScreenTime {
        if var existing = try? await fetchScreenTime(userID: userID, appName: appName, date: date) {
            existing.timeUsedMinutes = timeUsedMinutes
            return try await updateScreenTime(existing)
        } else {
            // Create new record if doesn't exist
            return try await setScreenTime(
                userID: userID,
                appName: appName,
                limitMinutes: 60, // Default limit
                timeUsedMinutes: timeUsedMinutes,
                date: date
            )
        }
    }

    /// Increments time used for an app
    func incrementTimeUsed(userID: String, appName: String, additionalMinutes: Int, date: Date = Date()) async throws -> ZFScreenTime {
        if var existing = try? await fetchScreenTime(userID: userID, appName: appName, date: date) {
            existing.timeUsedMinutes += additionalMinutes
            return try await updateScreenTime(existing)
        } else {
            // Create new record if doesn't exist
            return try await setScreenTime(
                userID: userID,
                appName: appName,
                limitMinutes: 60, // Default limit
                timeUsedMinutes: additionalMinutes,
                date: date
            )
        }
    }

    /// Updates limit for an app
    func updateLimit(userID: String, appName: String, limitMinutes: Int, date: Date = Date()) async throws -> ZFScreenTime {
        if var existing = try? await fetchScreenTime(userID: userID, appName: appName, date: date) {
            existing.limitMinutes = limitMinutes
            return try await updateScreenTime(existing)
        } else {
            // Create new record if doesn't exist
            return try await setScreenTime(
                userID: userID,
                appName: appName,
                limitMinutes: limitMinutes,
                timeUsedMinutes: 0,
                date: date
            )
        }
    }

    // MARK: - Statistics
    /// Calculates total screen time for a date
    func calculateTotalScreenTime(userID: String, date: Date) async throws -> Int {
        let screenTimeRecords = try await fetchScreenTimeForDate(userID: userID, date: date)
        return screenTimeRecords.reduce(0) { $0 + $1.timeUsedMinutes }
    }

    /// Calculates total screen time limit for a date
    func calculateTotalLimit(userID: String, date: Date) async throws -> Int {
        let screenTimeRecords = try await fetchScreenTimeForDate(userID: userID, date: date)
        return screenTimeRecords.reduce(0) { $0 + $1.limitMinutes }
    }

    /// Gets apps exceeding their limits
    func getAppsExceedingLimit(userID: String, date: Date) async throws -> [ZFScreenTime] {
        let screenTimeRecords = try await fetchScreenTimeForDate(userID: userID, date: date)
        return screenTimeRecords.filter { $0.timeUsedMinutes > $0.limitMinutes }
    }

    // MARK: - Delete Screen Time
    /// Deletes a screen time record
    /// TODO: Add authentication and authorization checks
    func deleteScreenTime(recordID: CKRecord.ID) async throws {
        try await cloudKit.delete(recordID: recordID, from: .private)
        print("✅ Deleted screen time record: \(recordID)")
    }

    // MARK: - Batch Operations
    /// Batch updates screen time for multiple apps
    func batchUpdateScreenTime(_ screenTimeData: [(userID: String, appName: String, limitMinutes: Int, timeUsedMinutes: Int, date: Date)]) async throws -> [ZFScreenTime] {
        var records: [CKRecord] = []

        for data in screenTimeData {
            let user = try await userService.fetchUser(byIdentifier: data.userID)
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

            let screenTime = ZFScreenTime(
                userRef: userRef,
                appName: data.appName,
                limitMinutes: data.limitMinutes,
                timeUsedMinutes: data.timeUsedMinutes,
                date: data.date
            )

            records.append(screenTime.toCKRecord())
        }

        let savedRecords = try await cloudKit.saveRecords(records, to: .private)
        return savedRecords.map { ZFScreenTime(from: $0) }
    }
}
