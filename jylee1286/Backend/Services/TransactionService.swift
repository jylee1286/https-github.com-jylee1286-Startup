//
//  TransactionService.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation
import CloudKit

/// Service for Transaction-related CloudKit operations
class TransactionService {
    private let cloudKit = CloudKitManager.shared
    private let userService = UserService()

    // MARK: - Create Transaction
    /// Creates a new transaction record
    /// TODO: Add authentication to ensure user can only create their own transactions
    func createTransaction(
        userID: String,
        transactionType: ZFTransaction.TransactionType,
        itemName: String,
        amount: Int,
        metadata: [String: Any] = [:]
    ) async throws -> ZFTransaction {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let transaction = ZFTransaction(
            userRef: userRef,
            transactionType: transactionType,
            itemName: itemName,
            amount: amount,
            metadata: metadata
        )

        let record = transaction.toCKRecord()
        let savedRecord = try await cloudKit.save(record: record, to: .private)

        return ZFTransaction(from: savedRecord)
    }

    // MARK: - Fetch Transactions
    /// Fetches all transactions for a user
    /// TODO: Add authentication check to ensure user can only see their transactions
    func fetchTransactionsForUser(userID: String, limit: Int? = nil) async throws -> [ZFTransaction] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let predicate = NSPredicate(format: "userRef == %@", userRef)
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)

        let records = try await cloudKit.query(
            recordType: RecordType.transaction,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            resultsLimit: limit,
            from: .private
        )

        return records.map { ZFTransaction(from: $0) }
    }

    /// Fetches transactions by type
    func fetchTransactionsByType(
        userID: String,
        type: ZFTransaction.TransactionType,
        limit: Int? = nil
    ) async throws -> [ZFTransaction] {
        let allTransactions = try await fetchTransactionsForUser(userID: userID, limit: limit)
        return allTransactions.filter { $0.transactionType == type }
    }

    /// Fetches recent transactions
    func fetchRecentTransactions(userID: String, limit: Int = 10) async throws -> [ZFTransaction] {
        return try await fetchTransactionsForUser(userID: userID, limit: limit)
    }

    /// Fetches a specific transaction
    func fetchTransaction(recordID: CKRecord.ID) async throws -> ZFTransaction {
        let record = try await cloudKit.fetch(recordID: recordID, from: .private)
        return ZFTransaction(from: record)
    }

    // MARK: - Transaction Statistics
    /// Calculates total earned coins
    func calculateTotalEarned(forUserID userID: String) async throws -> Int {
        let earnedTransactions = try await fetchTransactionsByType(userID: userID, type: .earn)
        return earnedTransactions.reduce(0) { $0 + $1.amount }
    }

    /// Calculates total spent coins
    func calculateTotalSpent(forUserID userID: String) async throws -> Int {
        let spentTransactions = try await fetchTransactionsByType(userID: userID, type: .spend)
        return spentTransactions.reduce(0) { $0 + $1.amount }
    }

    /// Fetches transaction history for a date range
    func fetchTransactionHistory(
        userID: String,
        startDate: Date,
        endDate: Date
    ) async throws -> [ZFTransaction] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let predicate = NSPredicate(
            format: "userRef == %@ AND createdAt >= %@ AND createdAt <= %@",
            userRef,
            startDate as NSDate,
            endDate as NSDate
        )
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)

        let records = try await cloudKit.query(
            recordType: RecordType.transaction,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            from: .private
        )

        return records.map { ZFTransaction(from: $0) }
    }

    // MARK: - Delete Transaction
    /// Deletes a transaction
    /// TODO: Add authentication and authorization checks
    func deleteTransaction(recordID: CKRecord.ID) async throws {
        try await cloudKit.delete(recordID: recordID, from: .private)
        print("✅ Deleted transaction: \(recordID)")
    }

    // MARK: - Convenience Methods
    /// Records a coin earning event
    func recordEarning(userID: String, itemName: String, amount: Int, metadata: [String: Any] = [:]) async throws -> ZFTransaction {
        return try await createTransaction(
            userID: userID,
            transactionType: .earn,
            itemName: itemName,
            amount: amount,
            metadata: metadata
        )
    }

    /// Records a coin spending event
    func recordSpending(userID: String, itemName: String, amount: Int, metadata: [String: Any] = [:]) async throws -> ZFTransaction {
        return try await createTransaction(
            userID: userID,
            transactionType: .spend,
            itemName: itemName,
            amount: amount,
            metadata: metadata
        )
    }
}
