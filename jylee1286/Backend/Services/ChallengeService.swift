//
//  ChallengeService.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation
import CloudKit

/// Service for Challenge-related CloudKit operations
class ChallengeService {
    private let cloudKit = CloudKitManager.shared
    private let userService = UserService()

    // MARK: - Create Challenge
    /// Creates a new challenge
    /// TODO: Validate user authentication before creating challenges
    func createChallenge(
        title: String,
        description: String,
        reward: Int,
        assignedToUserID: String,
        createdByUserID: String,
        challengeType: String,
        targetValue: Int
    ) async throws -> ZFChallenge {
        // Fetch user references
        let assignedUser = try await userService.fetchUser(byIdentifier: assignedToUserID)
        let creatorUser = try await userService.fetchUser(byIdentifier: createdByUserID)

        let assignedToRef = CKRecord.Reference(recordID: assignedUser.recordID, action: .none)
        let createdByRef = CKRecord.Reference(recordID: creatorUser.recordID, action: .none)

        let challenge = ZFChallenge(
            title: title,
            description: description,
            reward: reward,
            assignedTo: assignedToRef,
            createdBy: createdByRef,
            challengeType: challengeType,
            targetValue: targetValue
        )

        let record = challenge.toCKRecord()
        let savedRecord = try await cloudKit.save(record: record, to: .private)

        return ZFChallenge(from: savedRecord)
    }

    // MARK: - Fetch Challenges
    /// Fetches all challenges assigned to a user
    /// TODO: Add authentication check to ensure user can only see their challenges
    func fetchChallengesForUser(userID: String) async throws -> [ZFChallenge] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let predicate = NSPredicate(format: "assignedTo == %@", userRef)
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)

        let records = try await cloudKit.query(
            recordType: RecordType.challenge,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            from: .private
        )

        return records.map { ZFChallenge(from: $0) }
    }

    /// Fetches challenges created by a user
    func fetchChallengesCreatedByUser(userID: String) async throws -> [ZFChallenge] {
        let user = try await userService.fetchUser(byIdentifier: userID)
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)

        let predicate = NSPredicate(format: "createdBy == %@", userRef)
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)

        let records = try await cloudKit.query(
            recordType: RecordType.challenge,
            predicate: predicate,
            sortDescriptors: [sortDescriptor],
            from: .private
        )

        return records.map { ZFChallenge(from: $0) }
    }

    /// Fetches a specific challenge
    func fetchChallenge(recordID: CKRecord.ID) async throws -> ZFChallenge {
        let record = try await cloudKit.fetch(recordID: recordID, from: .private)
        return ZFChallenge(from: record)
    }

    /// Fetches active challenges for a user
    func fetchActiveChallenges(forUserID userID: String) async throws -> [ZFChallenge] {
        let allChallenges = try await fetchChallengesForUser(userID: userID)
        return allChallenges.filter { $0.completed == .pending }
    }

    /// Fetches completed challenges for a user
    func fetchCompletedChallenges(forUserID userID: String) async throws -> [ZFChallenge] {
        let allChallenges = try await fetchChallengesForUser(userID: userID)
        return allChallenges.filter { $0.completed == .completed }
    }

    // MARK: - Update Challenge
    /// Updates a challenge
    func updateChallenge(_ challenge: ZFChallenge) async throws -> ZFChallenge {
        let record = challenge.toCKRecord()
        let savedRecord = try await cloudKit.save(record: record, to: .private)
        return ZFChallenge(from: savedRecord)
    }

    /// Marks a challenge as completed
    /// TODO: Add validation and reward distribution with authentication
    func completeChallenge(recordID: CKRecord.ID, userID: String) async throws -> ZFChallenge {
        var challenge = try await fetchChallenge(recordID: recordID)

        // Verify challenge is assigned to the user
        let user = try await userService.fetchUser(byIdentifier: userID)
        guard challenge.assignedTo.recordID == user.recordID else {
            throw ChallengeServiceError.notAuthorized
        }

        challenge.completed = .completed
        challenge.completedAt = Date()

        let updatedChallenge = try await updateChallenge(challenge)

        // Award coins to user
        _ = try await userService.addCoins(for: userID, amount: challenge.reward)

        return updatedChallenge
    }

    /// Marks a challenge as failed
    func failChallenge(recordID: CKRecord.ID, userID: String) async throws -> ZFChallenge {
        var challenge = try await fetchChallenge(recordID: recordID)

        let user = try await userService.fetchUser(byIdentifier: userID)
        guard challenge.assignedTo.recordID == user.recordID else {
            throw ChallengeServiceError.notAuthorized
        }

        challenge.completed = .failed
        challenge.completedAt = Date()

        return try await updateChallenge(challenge)
    }

    // MARK: - Delete Challenge
    /// Deletes a challenge
    /// TODO: Add authorization check - only creator should be able to delete
    func deleteChallenge(recordID: CKRecord.ID) async throws {
        try await cloudKit.delete(recordID: recordID, from: .private)
        print("✅ Deleted challenge: \(recordID)")
    }

    // MARK: - Batch Operations
    /// Creates multiple challenges at once
    func createChallenges(_ challengeData: [(title: String, description: String, reward: Int, assignedToUserID: String, createdByUserID: String, challengeType: String, targetValue: Int)]) async throws -> [ZFChallenge] {
        var records: [CKRecord] = []

        for data in challengeData {
            let assignedUser = try await userService.fetchUser(byIdentifier: data.assignedToUserID)
            let creatorUser = try await userService.fetchUser(byIdentifier: data.createdByUserID)

            let assignedToRef = CKRecord.Reference(recordID: assignedUser.recordID, action: .none)
            let createdByRef = CKRecord.Reference(recordID: creatorUser.recordID, action: .none)

            let challenge = ZFChallenge(
                title: data.title,
                description: data.description,
                reward: data.reward,
                assignedTo: assignedToRef,
                createdBy: createdByRef,
                challengeType: data.challengeType,
                targetValue: data.targetValue
            )

            records.append(challenge.toCKRecord())
        }

        let savedRecords = try await cloudKit.saveRecords(records, to: .private)
        return savedRecords.map { ZFChallenge(from: $0) }
    }
}

// MARK: - Challenge Service Errors
enum ChallengeServiceError: Error, LocalizedError {
    case notAuthorized
    case challengeNotFound
    case invalidChallengeData

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Not authorized to perform this action"
        case .challengeNotFound:
            return "Challenge not found"
        case .invalidChallengeData:
            return "Invalid challenge data"
        }
    }
}
