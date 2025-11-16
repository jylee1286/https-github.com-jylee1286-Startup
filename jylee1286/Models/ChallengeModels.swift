//
//  ChallengeModels.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation

enum ChallengeType {
    case percentReduction(appName: String, percent: Int)
    case timeReduction(appName: String, minutes: Int)
    case totalScreenTime(minutes: Int)
    case streakMaintenance(days: Int)
}

enum ChallengeStatus {
    case active
    case pending // Received from others, awaiting acceptance
    case completed
    case failed
}

struct Challenge: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let type: ChallengeType
    var status: ChallengeStatus
    let reward: Int // Coins
    let senderName: String? // nil if self-initiated
    let startDate: Date
    let endDate: Date

    var isFromFriend: Bool {
        senderName != nil
    }

    var daysRemaining: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: endDate).day ?? 0
        return max(0, days)
    }

    var isExpired: Bool {
        Date() > endDate
    }
}

struct ChallengesData {
    var activeChallenges: [Challenge]
    var pendingChallenges: [Challenge]
    var pastChallenges: [Challenge]

    var allActiveChallenges: [Challenge] {
        activeChallenges.filter { $0.status == .active }
    }

    var allPendingChallenges: [Challenge] {
        pendingChallenges.filter { $0.status == .pending }
    }

    var allPastChallenges: [Challenge] {
        pastChallenges.filter { $0.status == .completed || $0.status == .failed }
    }

    // Mock data
    static var mock: ChallengesData {
        let calendar = Calendar.current
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let weekFromNow = calendar.date(byAdding: .day, value: 7, to: today)!
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        return ChallengesData(
            activeChallenges: [
                Challenge(
                    title: "Social Media Detox",
                    description: "Reduce Instagram usage by 50% today",
                    type: .percentReduction(appName: "Instagram", percent: 50),
                    status: .active,
                    reward: 50,
                    senderName: nil,
                    startDate: today,
                    endDate: tomorrow
                ),
                Challenge(
                    title: "Less TikTok Time",
                    description: "Use TikTok for 15 minutes less than usual",
                    type: .timeReduction(appName: "TikTok", minutes: 15),
                    status: .active,
                    reward: 30,
                    senderName: nil,
                    startDate: today,
                    endDate: tomorrow
                ),
                Challenge(
                    title: "Screen Time Master",
                    description: "Keep total screen time under 90 minutes",
                    type: .totalScreenTime(minutes: 90),
                    status: .active,
                    reward: 75,
                    senderName: nil,
                    startDate: today,
                    endDate: tomorrow
                )
            ],
            pendingChallenges: [
                Challenge(
                    title: "Instagram Challenge",
                    description: "Reduce Instagram usage by 50% today",
                    type: .percentReduction(appName: "Instagram", percent: 50),
                    status: .pending,
                    reward: 60,
                    senderName: "Sarah",
                    startDate: today,
                    endDate: tomorrow
                ),
                Challenge(
                    title: "TikTok Reduction",
                    description: "Use TikTok for 15 minutes less today",
                    type: .timeReduction(appName: "TikTok", minutes: 15),
                    status: .pending,
                    reward: 40,
                    senderName: "Mike",
                    startDate: today,
                    endDate: tomorrow
                ),
                Challenge(
                    title: "YouTube Detox",
                    description: "Reduce YouTube usage by 30%",
                    type: .percentReduction(appName: "YouTube", percent: 30),
                    status: .pending,
                    reward: 55,
                    senderName: "Alex",
                    startDate: today,
                    endDate: tomorrow
                ),
                Challenge(
                    title: "Weekly Streak",
                    description: "Maintain your daily check-in streak for 7 days",
                    type: .streakMaintenance(days: 7),
                    status: .pending,
                    reward: 100,
                    senderName: "Emma",
                    startDate: today,
                    endDate: weekFromNow
                )
            ],
            pastChallenges: [
                Challenge(
                    title: "Social Media Fast",
                    description: "No Instagram for 24 hours",
                    type: .percentReduction(appName: "Instagram", percent: 100),
                    status: .completed,
                    reward: 100,
                    senderName: "Jordan",
                    startDate: yesterday,
                    endDate: today
                ),
                Challenge(
                    title: "Daily Limit Goal",
                    description: "Stay under 120 minutes total screen time",
                    type: .totalScreenTime(minutes: 120),
                    status: .completed,
                    reward: 50,
                    senderName: nil,
                    startDate: yesterday,
                    endDate: today
                ),
                Challenge(
                    title: "Twitter Break",
                    description: "Use Twitter for 20 minutes less",
                    type: .timeReduction(appName: "Twitter", minutes: 20),
                    status: .failed,
                    reward: 35,
                    senderName: "Chris",
                    startDate: calendar.date(byAdding: .day, value: -2, to: today)!,
                    endDate: yesterday
                )
            ]
        )
    }
}
