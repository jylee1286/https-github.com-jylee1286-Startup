//
//  CloudKitViewModel.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//
//  Example ViewModel demonstrating CloudKit integration with SwiftUI
//

import Foundation
import SwiftUI
import CloudKit
import Combine

@MainActor
class CloudKitViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentUser: ZFUser?
    @Published var challenges: [ZFChallenge] = []
    @Published var transactions: [ZFTransaction] = []
    @Published var screenTimeData: [ZFScreenTime] = []

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var iCloudAvailable: Bool = false

    // MARK: - Services
    private let cloudKit = CloudKitManager.shared
    private let userService = UserService()
    private let challengeService = ChallengeService()
    private let transactionService = TransactionService()
    private let screenTimeService = ScreenTimeService()
    private let authManager = AuthenticationManager.shared

    // MARK: - Initialization
    init() {
        Task {
            await checkiCloudStatus()
            await loadUserData()
        }
    }

    // MARK: - iCloud Status
    func checkiCloudStatus() async {
        do {
            iCloudAvailable = try await cloudKit.checkiCloudStatus()
        } catch {
            errorMessage = "iCloud not available: \(error.localizedDescription)"
            iCloudAvailable = false
        }
    }

    // MARK: - User Operations
    /// Loads current user data
    /// TODO: Use authenticated user ID instead of mock ID
    func loadUserData() async {
        isLoading = true
        errorMessage = nil

        do {
            // TODO: Replace with authenticated user ID
            let userID = try await cloudKit.getCurrentUserID()

            // Try to fetch existing user
            if let user = try? await userService.fetchUser(byIdentifier: userID) {
                currentUser = user
            } else {
                // Create new user if doesn't exist
                currentUser = try await createUser(displayName: "New User")
            }

            // Load related data
            await loadChallenges()
            await loadTransactions()
            await loadScreenTimeData()

        } catch {
            errorMessage = "Failed to load user data: \(error.localizedDescription)"
        }

        isLoading = false
    }

    /// Creates a new user
    func createUser(displayName: String, coins: Int = 0, streak: Int = 0) async throws -> ZFUser {
        let user = try await userService.createUser(displayName: displayName, coins: coins, streak: streak)
        currentUser = user
        return user
    }

    /// Updates user display name
    func updateDisplayName(_ newName: String) async {
        guard var user = currentUser else { return }

        isLoading = true

        do {
            user.displayName = newName
            let updatedUser = try await userService.updateUser(user)
            currentUser = updatedUser
        } catch {
            errorMessage = "Failed to update display name: \(error.localizedDescription)"
        }

        isLoading = false
    }

    /// Adds coins to current user
    func addCoins(_ amount: Int, itemName: String = "Reward") async {
        guard let user = currentUser else { return }

        do {
            // Add coins to user
            let updatedUser = try await userService.addCoins(for: user.userIdentifier, amount: amount)
            currentUser = updatedUser

            // Record transaction
            _ = try await transactionService.recordEarning(
                userID: user.userIdentifier,
                itemName: itemName,
                amount: amount
            )

            // Reload transactions
            await loadTransactions()
        } catch {
            errorMessage = "Failed to add coins: \(error.localizedDescription)"
        }
    }

    /// Updates user streak
    func updateStreak(_ newStreak: Int) async {
        guard let user = currentUser else { return }

        do {
            let updatedUser = try await userService.updateStreak(for: user.userIdentifier, streak: newStreak)
            currentUser = updatedUser
        } catch {
            errorMessage = "Failed to update streak: \(error.localizedDescription)"
        }
    }

    // MARK: - Challenge Operations
    /// Loads challenges for current user
    func loadChallenges() async {
        guard let user = currentUser else { return }

        do {
            challenges = try await challengeService.fetchChallengesForUser(userID: user.userIdentifier)
        } catch {
            errorMessage = "Failed to load challenges: \(error.localizedDescription)"
        }
    }

    /// Creates a new challenge
    /// TODO: Add authentication check
    func createChallenge(
        title: String,
        description: String,
        reward: Int,
        assignedToUserID: String,
        challengeType: String,
        targetValue: Int
    ) async {
        guard let user = currentUser else { return }

        isLoading = true

        do {
            _ = try await challengeService.createChallenge(
                title: title,
                description: description,
                reward: reward,
                assignedToUserID: assignedToUserID,
                createdByUserID: user.userIdentifier,
                challengeType: challengeType,
                targetValue: targetValue
            )

            await loadChallenges()
        } catch {
            errorMessage = "Failed to create challenge: \(error.localizedDescription)"
        }

        isLoading = false
    }

    /// Completes a challenge
    func completeChallenge(recordID: CKRecord.ID) async {
        guard let user = currentUser else { return }

        isLoading = true

        do {
            let completedChallenge = try await challengeService.completeChallenge(
                recordID: recordID,
                userID: user.userIdentifier
            )

            // Reload user data (coins were updated)
            await loadUserData()

            print("✅ Completed challenge: \(completedChallenge.title)")
        } catch {
            errorMessage = "Failed to complete challenge: \(error.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Transaction Operations
    /// Loads transactions for current user
    func loadTransactions(limit: Int = 20) async {
        guard let user = currentUser else { return }

        do {
            transactions = try await transactionService.fetchRecentTransactions(
                userID: user.userIdentifier,
                limit: limit
            )
        } catch {
            errorMessage = "Failed to load transactions: \(error.localizedDescription)"
        }
    }

    // MARK: - Screen Time Operations
    /// Loads screen time data for today
    func loadScreenTimeData() async {
        guard let user = currentUser else { return }

        do {
            screenTimeData = try await screenTimeService.fetchScreenTimeForDate(
                userID: user.userIdentifier,
                date: Date()
            )
        } catch {
            errorMessage = "Failed to load screen time data: \(error.localizedDescription)"
        }
    }

    /// Sets screen time limit for an app
    func setScreenTimeLimit(appName: String, limitMinutes: Int) async {
        guard let user = currentUser else { return }

        do {
            let screenTime = try await screenTimeService.updateLimit(
                userID: user.userIdentifier,
                appName: appName,
                limitMinutes: limitMinutes,
                date: Date()
            )

            // Add to local array if new
            if !screenTimeData.contains(where: { $0.appName == appName }) {
                screenTimeData.append(screenTime)
            } else {
                // Update existing
                if let index = screenTimeData.firstIndex(where: { $0.appName == appName }) {
                    screenTimeData[index] = screenTime
                }
            }
        } catch {
            errorMessage = "Failed to set screen time limit: \(error.localizedDescription)"
        }
    }

    /// Updates time used for an app
    func updateTimeUsed(appName: String, minutes: Int) async {
        guard let user = currentUser else { return }

        do {
            let screenTime = try await screenTimeService.updateTimeUsed(
                userID: user.userIdentifier,
                appName: appName,
                timeUsedMinutes: minutes,
                date: Date()
            )

            // Update local array
            if let index = screenTimeData.firstIndex(where: { $0.appName == appName }) {
                screenTimeData[index] = screenTime
            } else {
                screenTimeData.append(screenTime)
            }
        } catch {
            errorMessage = "Failed to update time used: \(error.localizedDescription)"
        }
    }

    // MARK: - Error Handling
    func clearError() {
        errorMessage = nil
    }
}
