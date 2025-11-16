//
//  ChallengesView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

struct ChallengesView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var challengesData: ChallengesData
    @Binding var dashboardData: DashboardData
    @State private var selectedTab: ChallengeTabSelector.Tab = .active

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Selector
                ChallengeTabSelector(
                    selectedTab: $selectedTab,
                    activeChallengesCount: challengesData.allActiveChallenges.count,
                    receivedChallengesCount: challengesData.allPendingChallenges.count,
                    pastChallengesCount: challengesData.allPastChallenges.count
                )
                .padding()

                // Content
                ScrollView {
                    VStack(spacing: 16) {
                        switch selectedTab {
                        case .active:
                            activeChallengesSection
                        case .received:
                            receivedChallengesSection
                        case .past:
                            pastChallengesSection
                        }
                    }
                    .padding()
                }
                .background(Color.appBackground)
            }
            .navigationTitle("Challenges")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.appEarthBrown)
                    }
                }
            }
        }
    }

    // MARK: - Active Challenges Section
    private var activeChallengesSection: some View {
        Group {
            if challengesData.allActiveChallenges.isEmpty {
                ChallengesEmptyState(
                    message: "No active challenges.\nAccept challenges from friends to get started!",
                    iconName: "trophy"
                )
            } else {
                VStack(spacing: 12) {
                    ForEach(challengesData.allActiveChallenges) { challenge in
                        ChallengeCard(
                            challenge: challenge,
                            onAccept: nil,
                            onDecline: nil
                        )
                    }
                }
            }
        }
    }

    // MARK: - Received Challenges Section
    private var receivedChallengesSection: some View {
        Group {
            if challengesData.allPendingChallenges.isEmpty {
                ChallengesEmptyState(
                    message: "No pending challenges.\nYour friends haven't sent you any challenges yet!",
                    iconName: "envelope.open"
                )
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Accept challenges from friends to earn bonus coins!")
                        .font(.system(size: 14))
                        .foregroundColor(.appEarthBrown)
                        .padding(.horizontal, 4)

                    ForEach(challengesData.pendingChallenges.indices, id: \.self) { index in
                        ChallengeCard(
                            challenge: challengesData.pendingChallenges[index],
                            onAccept: {
                                acceptChallenge(at: index)
                            },
                            onDecline: {
                                declineChallenge(at: index)
                            }
                        )
                    }
                }
            }
        }
    }

    // MARK: - Past Challenges Section
    private var pastChallengesSection: some View {
        Group {
            if challengesData.allPastChallenges.isEmpty {
                ChallengesEmptyState(
                    message: "No past challenges yet.\nComplete your first challenge to see it here!",
                    iconName: "clock.arrow.circlepath"
                )
            } else {
                VStack(spacing: 12) {
                    ForEach(challengesData.allPastChallenges) { challenge in
                        ChallengeCard(
                            challenge: challenge,
                            onAccept: nil,
                            onDecline: nil
                        )
                    }
                }
            }
        }
    }

    // MARK: - Challenge Actions
    private func acceptChallenge(at index: Int) {
        let challenge = challengesData.pendingChallenges[index]

        // Update challenge status
        challengesData.pendingChallenges[index].status = .active
        challengesData.activeChallenges.append(challengesData.pendingChallenges[index])
        challengesData.pendingChallenges.remove(at: index)

        // Apply challenge to app screen time limits
        applyChallenge(challenge)

        print("Accepted challenge: \(challenge.title)")
    }

    private func declineChallenge(at index: Int) {
        let challenge = challengesData.pendingChallenges[index]
        challengesData.pendingChallenges.remove(at: index)
        print("Declined challenge: \(challenge.title)")
    }

    private func applyChallenge(_ challenge: Challenge) {
        switch challenge.type {
        case .percentReduction(let appName, let percent):
            applyPercentReduction(appName: appName, percent: percent)

        case .timeReduction(let appName, let minutes):
            applyTimeReduction(appName: appName, minutes: minutes)

        case .totalScreenTime(let minutes):
            dashboardData.screenTimeGoal = minutes

        case .streakMaintenance:
            // No immediate dashboard changes needed
            break
        }
    }

    private func applyPercentReduction(appName: String, percent: Int) {
        if let index = dashboardData.apps.firstIndex(where: { $0.appName.lowercased() == appName.lowercased() }) {
            let currentLimit = dashboardData.apps[index].limitMinutes
            let reductionAmount = Int(Double(currentLimit) * (Double(percent) / 100.0))
            dashboardData.apps[index].limitMinutes = max(0, currentLimit - reductionAmount)
            print("Reduced \(appName) limit by \(percent)% (\(reductionAmount) min). New limit: \(dashboardData.apps[index].limitMinutes) min")
        } else {
            // App not found, add it with the reduced limit
            let defaultLimit = 60
            let reductionAmount = Int(Double(defaultLimit) * (Double(percent) / 100.0))
            let newLimit = max(0, defaultLimit - reductionAmount)
            let newApp = AppScreenTime(
                appName: appName,
                iconName: "app.fill",
                currentMinutes: 0,
                limitMinutes: newLimit,
                isTrackedAutomatically: false
            )
            dashboardData.apps.append(newApp)
            print("Added \(appName) with limit: \(newLimit) min")
        }
    }

    private func applyTimeReduction(appName: String, minutes: Int) {
        if let index = dashboardData.apps.firstIndex(where: { $0.appName.lowercased() == appName.lowercased() }) {
            dashboardData.apps[index].limitMinutes = max(0, dashboardData.apps[index].limitMinutes - minutes)
            print("Reduced \(appName) limit by \(minutes) min. New limit: \(dashboardData.apps[index].limitMinutes) min")
        } else {
            // App not found, add it with the reduced limit
            let defaultLimit = 60
            let newLimit = max(0, defaultLimit - minutes)
            let newApp = AppScreenTime(
                appName: appName,
                iconName: "app.fill",
                currentMinutes: 0,
                limitMinutes: newLimit,
                isTrackedAutomatically: false
            )
            dashboardData.apps.append(newApp)
            print("Added \(appName) with limit: \(newLimit) min")
        }
    }
}

#Preview {
    ChallengesView(
        challengesData: .constant(ChallengesData.mock),
        dashboardData: .constant(DashboardData.mock)
    )
}
