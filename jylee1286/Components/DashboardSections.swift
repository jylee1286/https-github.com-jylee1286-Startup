//
//  DashboardSections.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

// MARK: - Daily Check-in Banner
struct DailyCheckInBanner: View {
    let onCheckIn: () -> Void

    var body: some View {
        CardView {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        Text("Daily Check-In")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.appDeepGreen)
                    }

                    Text("Keep your streak alive!")
                        .font(.system(size: 14))
                        .foregroundColor(.appEarthBrown)
                }

                Spacer()

                Button(action: onCheckIn) {
                    Text("Check In")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.appMediumGreen)
                        .cornerRadius(20)
                }
                .accessibilityLabel("Complete daily check-in")
            }
        }
    }
}

// MARK: - Stats Grid
struct StatsGrid: View {
    let dailyStreak: Int
    let coinBalance: Int
    let goalSuccessRate: Int
    let numberOfFriends: Int

    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ], spacing: 12) {
            StatCard(
                title: "Daily Streak",
                value: "\(dailyStreak)",
                iconName: "flame.fill",
                accessibilityLabel: "\(dailyStreak) day streak"
            )

            StatCard(
                title: "Coins",
                value: "\(coinBalance)",
                iconName: "dollarsign.circle.fill",
                accessibilityLabel: "\(coinBalance) coins"
            )

            StatCard(
                title: "Goal Success",
                value: "\(goalSuccessRate)%",
                iconName: "target",
                accessibilityLabel: "\(goalSuccessRate) percent goal success rate"
            )

            StatCard(
                title: "Friends",
                value: "\(numberOfFriends)",
                iconName: "person.2.fill",
                accessibilityLabel: "\(numberOfFriends) friends"
            )
        }
    }
}

// MARK: - Screen Time Goal
struct ScreenTimeGoalSection: View {
    let currentMinutes: Int
    let goalMinutes: Int
    let dailyStreak: Int

    var progress: Double {
        guard goalMinutes > 0 else { return 0 }
        return min(Double(currentMinutes) / Double(goalMinutes), 1.0)
    }

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Today's Screen Time Goal")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.appDeepGreen)

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.orange)
                        Text("\(dailyStreak)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.appDeepGreen)
                    }
                    .accessibilityLabel("\(dailyStreak) day streak")
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("\(currentMinutes) / \(goalMinutes) min")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appDeepGreen)

                        Spacer()

                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appMediumGreen)
                    }

                    ProgressBar(
                        progress: progress,
                        height: 16,
                        foregroundColor: currentMinutes > goalMinutes ? .red : .appMediumGreen
                    )
                }

                Text("Daily goal: \(goalMinutes) min")
                    .font(.system(size: 14))
                    .foregroundColor(.appEarthBrown)
            }
        }
    }
}

// MARK: - App Screen Time Row
struct AppScreenTimeRow: View {
    @Binding var app: AppScreenTime
    let onDelete: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: app.iconName)
                    .font(.system(size: 24))
                    .foregroundColor(.appMediumGreen)
                    .frame(width: 40, height: 40)
                    .background(Color.appSoftGreen.opacity(0.2))
                    .cornerRadius(8)
                    .accessibilityLabel("\(app.appName) icon")

                VStack(alignment: .leading, spacing: 4) {
                    Text(app.appName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appDeepGreen)

                    Text("\(app.currentMinutes) / \(app.limitMinutes) min")
                        .font(.system(size: 14))
                        .foregroundColor(.appEarthBrown)
                }

                Spacer()

                if !app.isTrackedAutomatically {
                    HStack(spacing: 8) {
                        Button(action: {
                            if app.currentMinutes > 0 {
                                app.currentMinutes -= 1
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.appEarthBrown)
                        }
                        .accessibilityLabel("Decrease \(app.appName) time")

                        Button(action: {
                            app.currentMinutes += 1
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.appMediumGreen)
                        }
                        .accessibilityLabel("Increase \(app.appName) time")
                    }
                }

                Button(action: onDelete) {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.red.opacity(0.7))
                }
                .accessibilityLabel("Delete \(app.appName)")
            }

            ProgressBar(
                progress: app.progress,
                height: 8,
                foregroundColor: app.currentMinutes > app.limitMinutes ? .red : .appMediumGreen
            )
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// MARK: - App Screen Time List
struct AppScreenTimeList: View {
    @Binding var apps: [AppScreenTime]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "App Screen Time")

            ForEach(apps.indices, id: \.self) { index in
                AppScreenTimeRow(
                    app: $apps[index],
                    onDelete: {
                        apps.remove(at: index)
                    }
                )
            }

            Text("Lovable app tracks automatically. For other apps, adjust manually.")
                .font(.system(size: 12))
                .foregroundColor(.appEarthBrown)
                .italic()
                .padding(.top, 4)
        }
    }
}

// MARK: - Active Challenges
struct ActiveChallengesSection: View {
    let challengesCount: Int
    let onViewChallenges: () -> Void

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.orange)

                    Text("Active Challenges")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.appDeepGreen)

                    Spacer()

                    Text("\(challengesCount)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.appMediumGreen)
                }

                Text("Complete challenges to earn bonus coins and unlock special rewards!")
                    .font(.system(size: 14))
                    .foregroundColor(.appEarthBrown)
                    .fixedSize(horizontal: false, vertical: true)

                PrimaryButton(title: "View Challenges", action: onViewChallenges)
            }
        }
    }
}
