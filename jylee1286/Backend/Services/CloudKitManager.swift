//
//  CloudKitManager.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation
import CloudKit

// MARK: - CloudKit Manager
/// Singleton manager for all CloudKit operations
/// TODO: Add authentication integration when implementing Sign in with Apple
class CloudKitManager {
    static let shared = CloudKitManager()

    // MARK: - Properties
    private let container: CKContainer
    private let privateDatabase: CKDatabase
    private let publicDatabase: CKDatabase

    private init() {
        // Use default container for now - will be configured in Xcode Capabilities
        // Container identifier format: iCloud.com.yourcompany.ZenFocus
        self.container = CKContainer.default()
        self.privateDatabase = container.privateCloudDatabase
        self.publicDatabase = container.publicCloudDatabase

        print("✅ CloudKit Manager initialized")
        print("   Container ID: \(container.containerIdentifier ?? "not configured")")
    }

    // MARK: - User Authentication
    /// Returns the current authenticated user's identifier
    /// - Returns: User identifier string
    func getCurrentUserID() async throws -> String {
        return try await AuthenticationManager.shared.getCurrentUserID()
    }

    /// Fetches the CloudKit user record ID
    /// TODO: Use this to link CloudKit records with authenticated users
    func fetchUserRecordID() async throws -> CKRecord.ID {
        return try await container.userRecordID()
    }

    // MARK: - iCloud Availability Check
    func checkiCloudStatus() async throws -> Bool {
        let status = try await container.accountStatus()

        switch status {
        case .available:
            print("✅ iCloud is available")
            return true
        case .noAccount:
            print("❌ No iCloud account")
            throw CloudKitError.noiCloudAccount
        case .restricted:
            print("❌ iCloud restricted")
            throw CloudKitError.iCloudRestricted
        case .couldNotDetermine:
            print("❌ Could not determine iCloud status")
            throw CloudKitError.iCloudStatusUnknown
        case .temporarilyUnavailable:
            print("⚠️ iCloud temporarily unavailable")
            throw CloudKitError.iCloudTemporarilyUnavailable
        @unknown default:
            throw CloudKitError.iCloudStatusUnknown
        }
    }

    // MARK: - Generic CRUD Operations
    /// Save a record to CloudKit
    func save(record: CKRecord, to database: DatabaseType = .private) async throws -> CKRecord {
        let db = database == .private ? privateDatabase : publicDatabase

        do {
            let savedRecord = try await db.save(record)
            print("✅ Saved record: \(savedRecord.recordType) - \(savedRecord.recordID)")
            return savedRecord
        } catch {
            print("❌ Failed to save record: \(error.localizedDescription)")
            throw CloudKitError.saveFailed(error)
        }
    }

    /// Fetch a record from CloudKit
    func fetch(recordID: CKRecord.ID, from database: DatabaseType = .private) async throws -> CKRecord {
        let db = database == .private ? privateDatabase : publicDatabase

        do {
            let record = try await db.record(for: recordID)
            print("✅ Fetched record: \(record.recordType) - \(record.recordID)")
            return record
        } catch {
            print("❌ Failed to fetch record: \(error.localizedDescription)")
            throw CloudKitError.fetchFailed(error)
        }
    }

    /// Delete a record from CloudKit
    func delete(recordID: CKRecord.ID, from database: DatabaseType = .private) async throws {
        let db = database == .private ? privateDatabase : publicDatabase

        do {
            _ = try await db.deleteRecord(withID: recordID)
            print("✅ Deleted record: \(recordID)")
        } catch {
            print("❌ Failed to delete record: \(error.localizedDescription)")
            throw CloudKitError.deleteFailed(error)
        }
    }

    /// Query records from CloudKit
    func query(
        recordType: String,
        predicate: NSPredicate = NSPredicate(value: true),
        sortDescriptors: [NSSortDescriptor] = [],
        resultsLimit: Int? = nil,
        from database: DatabaseType = .private
    ) async throws -> [CKRecord] {
        let db = database == .private ? privateDatabase : publicDatabase
        let query = CKQuery(recordType: recordType, predicate: predicate)
        query.sortDescriptors = sortDescriptors

        do {
            var allRecords: [CKRecord] = []
            var cursor: CKQueryOperation.Cursor?

            // Initial query
            let (results, nextCursor) = try await db.records(matching: query, resultsLimit: resultsLimit ?? CKQueryOperation.maximumResults)

            for (_, result) in results {
                if case .success(let record) = result {
                    allRecords.append(record)
                }
            }

            cursor = nextCursor

            // Fetch additional batches if cursor exists
            while cursor != nil {
                let (moreCKRecords, nextCursor) = try await db.records(continuingMatchFrom: cursor!, resultsLimit: resultsLimit ?? CKQueryOperation.maximumResults)

                for (_, result) in moreCKRecords {
                    if case .success(let record) = result {
                        allRecords.append(record)
                    }
                }

                cursor = nextCursor
            }

            print("✅ Queried \(allRecords.count) records of type: \(recordType)")
            return allRecords
        } catch {
            print("❌ Failed to query records: \(error.localizedDescription)")
            throw CloudKitError.queryFailed(error)
        }
    }

    // MARK: - Batch Operations
    /// Save multiple records
    func saveRecords(_ records: [CKRecord], to database: DatabaseType = .private) async throws -> [CKRecord] {
        let db = database == .private ? privateDatabase : publicDatabase

        do {
            let results = try await db.modifyRecords(saving: records, deleting: [])
            let savedRecords = results.saveResults.compactMap { try? $0.value.get() }
            print("✅ Batch saved \(savedRecords.count) records")
            return savedRecords
        } catch {
            print("❌ Batch save failed: \(error.localizedDescription)")
            throw CloudKitError.batchSaveFailed(error)
        }
    }

    // MARK: - Database Type
    enum DatabaseType {
        case `private`
        case `public`
    }
}

// MARK: - CloudKit Errors
enum CloudKitError: Error, LocalizedError {
    case noiCloudAccount
    case iCloudRestricted
    case iCloudStatusUnknown
    case iCloudTemporarilyUnavailable
    case notAuthenticated
    case saveFailed(Error)
    case fetchFailed(Error)
    case deleteFailed(Error)
    case queryFailed(Error)
    case batchSaveFailed(Error)

    var errorDescription: String? {
        switch self {
        case .noiCloudAccount:
            return "No iCloud account found. Please sign in to iCloud."
        case .iCloudRestricted:
            return "iCloud access is restricted."
        case .iCloudStatusUnknown:
            return "Could not determine iCloud status."
        case .iCloudTemporarilyUnavailable:
            return "iCloud is temporarily unavailable."
        case .notAuthenticated:
            return "User not authenticated."
        case .saveFailed(let error):
            return "Failed to save record: \(error.localizedDescription)"
        case .fetchFailed(let error):
            return "Failed to fetch record: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete record: \(error.localizedDescription)"
        case .queryFailed(let error):
            return "Failed to query records: \(error.localizedDescription)"
        case .batchSaveFailed(let error):
            return "Batch save failed: \(error.localizedDescription)"
        }
    }
}
