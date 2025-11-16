//
//  UserService.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation
import CloudKit

/// Service for User-related CloudKit operations
class UserService {
    private let cloudKit = CloudKitManager.shared

    // MARK: - Create User
    /// Creates a new user record
    /// TODO: Link with authenticated user ID from Sign in with Apple
    func createUser(displayName: String, coins: Int = 0, streak: Int = 0) async throws -> ZFUser {
        // TODO: Get authenticated user ID
        let userID = try await cloudKit.getCurrentUserID()

        // Check if user already exists
        if let existingUser = try? await fetchUser(byIdentifier: userID) {
            print("⚠️ User already exists: \(existingUser.displayName)")
            return existingUser
        }

        let user = ZFUser(userIdentifier: userID, displayName: displayName, coins: coins, streak: streak)
        let record = user.toCKRecord()

        let savedRecord = try await cloudKit.save(record: record, to: .private)
        return ZFUser(from: savedRecord)
    }

    // MARK: - Fetch User
    /// Fetches user by their identifier
    /// TODO: Use authenticated user ID
    func fetchUser(byIdentifier userID: String) async throws -> ZFUser {
        let predicate = NSPredicate(format: "userIdentifier == %@", userID)
        let records = try await cloudKit.query(
            recordType: RecordType.user,
            predicate: predicate,
            resultsLimit: 1,
            from: .private
        )

        guard let record = records.first else {
            throw UserServiceError.userNotFound
        }

        return ZFUser(from: record)
    }

    /// Fetches the current user
    /// TODO: Use authenticated user ID
    func fetchCurrentUser() async throws -> ZFUser {
        let userID = try await cloudKit.getCurrentUserID()
        return try await fetchUser(byIdentifier: userID)
    }

    /// Fetch user by record ID
    func fetchUser(byRecordID recordID: CKRecord.ID) async throws -> ZFUser {
        let record = try await cloudKit.fetch(recordID: recordID, from: .private)
        return ZFUser(from: record)
    }

    // MARK: - Update User
    /// Updates user information
    func updateUser(_ user: ZFUser) async throws -> ZFUser {
        var updatedUser = user
        updatedUser.lastUpdated = Date()

        let record = updatedUser.toCKRecord()
        let savedRecord = try await cloudKit.save(record: record, to: .private)
        return ZFUser(from: savedRecord)
    }

    /// Updates user coins
    func updateCoins(for userID: String, amount: Int) async throws -> ZFUser {
        var user = try await fetchUser(byIdentifier: userID)
        user.coins = amount
        return try await updateUser(user)
    }

    /// Adds coins to user
    func addCoins(for userID: String, amount: Int) async throws -> ZFUser {
        var user = try await fetchUser(byIdentifier: userID)
        user.coins += amount
        return try await updateUser(user)
    }

    /// Updates user streak
    func updateStreak(for userID: String, streak: Int) async throws -> ZFUser {
        var user = try await fetchUser(byIdentifier: userID)
        user.streak = streak
        return try await updateUser(user)
    }

    // MARK: - Garden Data
    /// Uploads garden data as an asset
    func uploadGardenData(for userID: String, data: Data) async throws -> ZFUser {
        // Save data to temporary file
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("garden_\(UUID().uuidString).dat")
        try data.write(to: tempURL)

        let asset = CKAsset(fileURL: tempURL)

        var user = try await fetchUser(byIdentifier: userID)
        user.gardenDataURL = asset

        let updatedUser = try await updateUser(user)

        // Clean up temp file
        try? FileManager.default.removeItem(at: tempURL)

        return updatedUser
    }

    /// Downloads garden data
    func downloadGardenData(for userID: String) async throws -> Data? {
        let user = try await fetchUser(byIdentifier: userID)

        guard let asset = user.gardenDataURL,
              let fileURL = asset.fileURL else {
            return nil
        }

        return try Data(contentsOf: fileURL)
    }

    // MARK: - Friends Management
    /// Adds a friend reference
    func addFriend(userID: String, friendRecordID: CKRecord.ID) async throws -> ZFUser {
        var user = try await fetchUser(byIdentifier: userID)

        let friendRef = CKRecord.Reference(recordID: friendRecordID, action: .none)

        // Check if friend already exists
        if !user.friends.contains(where: { $0.recordID == friendRecordID }) {
            user.friends.append(friendRef)
        }

        return try await updateUser(user)
    }

    /// Removes a friend reference
    func removeFriend(userID: String, friendRecordID: CKRecord.ID) async throws -> ZFUser {
        var user = try await fetchUser(byIdentifier: userID)
        user.friends.removeAll { $0.recordID == friendRecordID }
        return try await updateUser(user)
    }

    /// Fetches all friends for a user
    func fetchFriends(for userID: String) async throws -> [ZFUser] {
        let user = try await fetchUser(byIdentifier: userID)

        var friends: [ZFUser] = []
        for friendRef in user.friends {
            if let friend = try? await fetchUser(byRecordID: friendRef.recordID) {
                friends.append(friend)
            }
        }

        return friends
    }

    // MARK: - Outfit Management
    /// Updates user outfit
    func updateOutfit(for userID: String, outfit: [String: Any]) async throws -> ZFUser {
        var user = try await fetchUser(byIdentifier: userID)
        user.outfit = outfit
        return try await updateUser(user)
    }

    // MARK: - Delete User
    /// Deletes a user record
    /// TODO: Add proper authentication checks before allowing deletion
    func deleteUser(userID: String) async throws {
        let user = try await fetchUser(byIdentifier: userID)
        try await cloudKit.delete(recordID: user.recordID, from: .private)
        print("✅ Deleted user: \(userID)")
    }

    // MARK: - Search Users
    /// Search users by display name (for friend discovery)
    /// TODO: Add privacy controls and authentication checks
    func searchUsers(byDisplayName name: String, limit: Int = 20) async throws -> [ZFUser] {
        let predicate = NSPredicate(format: "displayName CONTAINS[cd] %@", name)
        let records = try await cloudKit.query(
            recordType: RecordType.user,
            predicate: predicate,
            resultsLimit: limit,
            from: .public // Use public database for user discovery
        )

        return records.map { ZFUser(from: $0) }
    }
}

// MARK: - User Service Errors
enum UserServiceError: Error, LocalizedError {
    case userNotFound
    case userAlreadyExists
    case invalidUserData

    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "User not found"
        case .userAlreadyExists:
            return "User already exists"
        case .invalidUserData:
            return "Invalid user data"
        }
    }
}
