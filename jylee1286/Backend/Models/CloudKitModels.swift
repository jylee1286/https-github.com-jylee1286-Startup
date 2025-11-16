//
//  CloudKitModels.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation
import CloudKit

// MARK: - Record Type Names
struct RecordType {
    static let user = "User"
    static let challenge = "Challenge"
    static let transaction = "Transaction"
    static let screenTime = "ScreenTime"
}

// MARK: - User Model
struct ZFUser {
    let recordID: CKRecord.ID
    let userIdentifier: String // TODO: Replace with authenticated user ID from Sign in with Apple
    var displayName: String
    var coins: Int
    var streak: Int
    var friends: [CKRecord.Reference] // References to other User records
    var gardenDataURL: CKAsset?
    var outfit: [String: Any] // Dictionary for outfit customization
    var createdAt: Date
    var lastUpdated: Date

    // MARK: - CKRecord Conversion
    init(from record: CKRecord) {
        self.recordID = record.recordID
        self.userIdentifier = record["userIdentifier"] as? String ?? ""
        self.displayName = record["displayName"] as? String ?? "Anonymous"
        self.coins = (record["coins"] as? Int64).map(Int.init) ?? 0
        self.streak = (record["streak"] as? Int64).map(Int.init) ?? 0
        self.friends = record["friends"] as? [CKRecord.Reference] ?? []
        self.gardenDataURL = record["gardenDataURL"] as? CKAsset

        // Parse outfit from JSON string
        if let outfitJSON = record["outfit"] as? String,
           let data = outfitJSON.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            self.outfit = dict
        } else {
            self.outfit = [:]
        }

        self.createdAt = record["createdAt"] as? Date ?? Date()
        self.lastUpdated = record["lastUpdated"] as? Date ?? Date()
    }

    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.user, recordID: recordID)
        record["userIdentifier"] = userIdentifier as CKRecordValue
        record["displayName"] = displayName as CKRecordValue
        record["coins"] = coins as CKRecordValue
        record["streak"] = streak as CKRecordValue
        record["friends"] = friends as CKRecordValue
        record["gardenDataURL"] = gardenDataURL

        // Serialize outfit to JSON string
        if let jsonData = try? JSONSerialization.data(withJSONObject: outfit),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            record["outfit"] = jsonString as CKRecordValue
        }

        record["createdAt"] = createdAt as CKRecordValue
        record["lastUpdated"] = Date() as CKRecordValue

        return record
    }

    // MARK: - Initializer with mock data
    // TODO: Replace userIdentifier with real authenticated user ID
    init(userIdentifier: String, displayName: String, coins: Int = 0, streak: Int = 0) {
        self.recordID = CKRecord.ID(recordName: UUID().uuidString)
        self.userIdentifier = userIdentifier
        self.displayName = displayName
        self.coins = coins
        self.streak = streak
        self.friends = []
        self.gardenDataURL = nil
        self.outfit = [:]
        self.createdAt = Date()
        self.lastUpdated = Date()
    }
}

// MARK: - Challenge Model
struct ZFChallenge {
    let recordID: CKRecord.ID
    var title: String
    var description: String
    var reward: Int
    var assignedTo: CKRecord.Reference // Reference to User
    var createdBy: CKRecord.Reference // Reference to User
    var completed: ChallengeStatus
    var createdAt: Date
    var completedAt: Date?
    var challengeType: String
    var targetValue: Int

    enum ChallengeStatus: Int {
        case pending = 0
        case completed = 1
        case failed = 2
    }

    // MARK: - CKRecord Conversion
    init(from record: CKRecord) {
        self.recordID = record.recordID
        self.title = record["title"] as? String ?? ""
        self.description = record["description"] as? String ?? ""
        self.reward = (record["reward"] as? Int64).map(Int.init) ?? 0
        self.assignedTo = record["assignedTo"] as! CKRecord.Reference
        self.createdBy = record["createdBy"] as! CKRecord.Reference

        let statusValue = (record["completed"] as? Int64).map(Int.init) ?? 0
        self.completed = ChallengeStatus(rawValue: statusValue) ?? .pending

        self.createdAt = record["createdAt"] as? Date ?? Date()
        self.completedAt = record["completedAt"] as? Date
        self.challengeType = record["challengeType"] as? String ?? ""
        self.targetValue = (record["targetValue"] as? Int64).map(Int.init) ?? 0
    }

    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.challenge, recordID: recordID)
        record["title"] = title as CKRecordValue
        record["description"] = description as CKRecordValue
        record["reward"] = reward as CKRecordValue
        record["assignedTo"] = assignedTo
        record["createdBy"] = createdBy
        record["completed"] = completed.rawValue as CKRecordValue
        record["createdAt"] = createdAt as CKRecordValue
        if let completedAt = completedAt {
            record["completedAt"] = completedAt as CKRecordValue
        }
        record["challengeType"] = challengeType as CKRecordValue
        record["targetValue"] = targetValue as CKRecordValue

        return record
    }

    init(title: String, description: String, reward: Int, assignedTo: CKRecord.Reference, createdBy: CKRecord.Reference, challengeType: String, targetValue: Int) {
        self.recordID = CKRecord.ID(recordName: UUID().uuidString)
        self.title = title
        self.description = description
        self.reward = reward
        self.assignedTo = assignedTo
        self.createdBy = createdBy
        self.completed = .pending
        self.createdAt = Date()
        self.completedAt = nil
        self.challengeType = challengeType
        self.targetValue = targetValue
    }
}

// MARK: - Transaction Model
struct ZFTransaction {
    let recordID: CKRecord.ID
    var userRef: CKRecord.Reference
    var transactionType: TransactionType
    var itemName: String
    var amount: Int
    var createdAt: Date
    var metadata: [String: Any]

    enum TransactionType: String {
        case earn
        case spend
    }

    // MARK: - CKRecord Conversion
    init(from record: CKRecord) {
        self.recordID = record.recordID
        self.userRef = record["userRef"] as! CKRecord.Reference

        let typeString = record["transactionType"] as? String ?? "earn"
        self.transactionType = TransactionType(rawValue: typeString) ?? .earn

        self.itemName = record["itemName"] as? String ?? ""
        self.amount = (record["amount"] as? Int64).map(Int.init) ?? 0
        self.createdAt = record["createdAt"] as? Date ?? Date()

        // Parse metadata from JSON string
        if let metadataJSON = record["metadata"] as? String,
           let data = metadataJSON.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            self.metadata = dict
        } else {
            self.metadata = [:]
        }
    }

    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.transaction, recordID: recordID)
        record["userRef"] = userRef
        record["transactionType"] = transactionType.rawValue as CKRecordValue
        record["itemName"] = itemName as CKRecordValue
        record["amount"] = amount as CKRecordValue
        record["createdAt"] = createdAt as CKRecordValue

        // Serialize metadata to JSON string
        if let jsonData = try? JSONSerialization.data(withJSONObject: metadata),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            record["metadata"] = jsonString as CKRecordValue
        }

        return record
    }

    init(userRef: CKRecord.Reference, transactionType: TransactionType, itemName: String, amount: Int, metadata: [String: Any] = [:]) {
        self.recordID = CKRecord.ID(recordName: UUID().uuidString)
        self.userRef = userRef
        self.transactionType = transactionType
        self.itemName = itemName
        self.amount = amount
        self.createdAt = Date()
        self.metadata = metadata
    }
}

// MARK: - ScreenTime Model
struct ZFScreenTime {
    let recordID: CKRecord.ID
    var userRef: CKRecord.Reference
    var appName: String
    var limitMinutes: Int
    var timeUsedMinutes: Int
    var date: Date
    var createdAt: Date

    var progress: Double {
        guard limitMinutes > 0 else { return 0 }
        return min(Double(timeUsedMinutes) / Double(limitMinutes), 1.0)
    }

    // MARK: - CKRecord Conversion
    init(from record: CKRecord) {
        self.recordID = record.recordID
        self.userRef = record["userRef"] as! CKRecord.Reference
        self.appName = record["appName"] as? String ?? ""
        self.limitMinutes = (record["limitMinutes"] as? Int64).map(Int.init) ?? 0
        self.timeUsedMinutes = (record["timeUsedMinutes"] as? Int64).map(Int.init) ?? 0
        self.date = record["date"] as? Date ?? Date()
        self.createdAt = record["createdAt"] as? Date ?? Date()
    }

    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.screenTime, recordID: recordID)
        record["userRef"] = userRef
        record["appName"] = appName as CKRecordValue
        record["limitMinutes"] = limitMinutes as CKRecordValue
        record["timeUsedMinutes"] = timeUsedMinutes as CKRecordValue
        record["date"] = date as CKRecordValue
        record["createdAt"] = createdAt as CKRecordValue

        return record
    }

    init(userRef: CKRecord.Reference, appName: String, limitMinutes: Int, timeUsedMinutes: Int, date: Date = Date()) {
        self.recordID = CKRecord.ID(recordName: UUID().uuidString)
        self.userRef = userRef
        self.appName = appName
        self.limitMinutes = limitMinutes
        self.timeUsedMinutes = timeUsedMinutes
        self.date = date
        self.createdAt = Date()
    }
}
