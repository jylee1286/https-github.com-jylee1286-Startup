//
//  DashboardView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

struct DashboardView: View {
    @State private var dashboardData = DashboardData.mock
    @State private var challengesData = ChallengesData.mock
    @State private var showChallenges = false
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var isCompact: Bool {
        horizontalSizeClass == .compact
    }

    var totalActiveChallengesCount: Int {
        challengesData.allActiveChallenges.count
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Welcome Back!")
                        .font(.system(size: isCompact ? 32 : 40, weight: .bold, design: .rounded))
                        .foregroundColor(.appDeepGreen)
                        .multilineTextAlignment(.center)

                    Text("Stay focused and reach your goals today")
                        .font(.system(size: isCompact ? 16 : 18))
                        .foregroundColor(.appEarthBrown)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                .padding(.horizontal)

                // Daily Check-in Banner
                if dashboardData.isDailyCheckInAvailable {
                    DailyCheckInBanner {
                        handleCheckIn()
                    }
                    .padding(.horizontal)
                }

                // Main Stats Grid
                StatsGrid(
                    dailyStreak: dashboardData.dailyStreak,
                    coinBalance: dashboardData.coinBalance,
                    goalSuccessRate: dashboardData.goalSuccessRate,
                    numberOfFriends: dashboardData.numberOfFriends
                )
                .padding(.horizontal)

                // Today's Screen Time Goal
                ScreenTimeGoalSection(
                    currentMinutes: dashboardData.currentScreenTime,
                    goalMinutes: dashboardData.screenTimeGoal,
                    dailyStreak: dashboardData.dailyStreak
                )
                .padding(.horizontal)

                // App Screen Time List
                AppScreenTimeList(apps: $dashboardData.apps)
                    .padding(.horizontal)

                // Active Challenges
                ActiveChallengesSection(
                    challengesCount: totalActiveChallengesCount,
                    onViewChallenges: {
                        handleViewChallenges()
                    }
                )
                .padding(.horizontal)

                // Explore Garden Button
                VStack(spacing: 12) {
                    SectionHeader(title: "Your Garden")
                        .padding(.horizontal)

                    CardView {
                        VStack(spacing: 12) {
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.appMediumGreen)

                            Text("Visit your garden to see your progress grow!")
                                .font(.system(size: 14))
                                .foregroundColor(.appEarthBrown)
                                .multilineTextAlignment(.center)

                            PrimaryButton(
                                title: dashboardData.isGardenSetup ? "Explore Garden" : "Setup Garden",
                                action: {
                                    handleExploreGarden()
                                },
                                isDisabled: !dashboardData.isGardenSetup
                            )
                        }
                    }
                    .padding(.horizontal)
                }

                // Spacing at bottom
                Spacer(minLength: 20)
            }
            .padding(.bottom, 20)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .sheet(isPresented: $showChallenges) {
            ChallengesView(
                challengesData: $challengesData,
                dashboardData: $dashboardData
            )
        }
    }

    // MARK: - Actions
    private func handleCheckIn() {
        dashboardData.isDailyCheckInAvailable = false
        dashboardData.dailyStreak += 1
        dashboardData.coinBalance += 10
        print("Daily check-in completed!")
    }

    private func handleViewChallenges() {
        showChallenges = true
    }

    private func handleExploreGarden() {
        print("Explore garden tapped")
        // Navigate to garden view
    }
}

#Preview {
    DashboardView()
}
