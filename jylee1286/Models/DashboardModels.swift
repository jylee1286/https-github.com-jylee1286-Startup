//
//  DashboardModels.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import Foundation

struct AppScreenTime: Identifiable {
    let id = UUID()
    let appName: String
    let iconName: String
    var currentMinutes: Int
    var limitMinutes: Int
    var isTrackedAutomatically: Bool

    var progress: Double {
        guard limitMinutes > 0 else { return 0 }
        return min(Double(currentMinutes) / Double(limitMinutes), 1.0)
    }
}

struct DashboardData {
    var dailyStreak: Int
    var coinBalance: Int
    var goalSuccessRate: Int
    var numberOfFriends: Int
    var screenTimeGoal: Int // in minutes
    var currentScreenTime: Int // in minutes
    var isDailyCheckInAvailable: Bool
    var apps: [AppScreenTime]
    var activeChallengesCount: Int
    var isGardenSetup: Bool

    var screenTimeProgress: Double {
        guard screenTimeGoal > 0 else { return 0 }
        return min(Double(currentScreenTime) / Double(screenTimeGoal), 1.0)
    }

    // Mock data for testing
    static var mock: DashboardData {
        DashboardData(
            dailyStreak: 7,
            coinBalance: 1250,
            goalSuccessRate: 85,
            numberOfFriends: 23,
            screenTimeGoal: 120,
            currentScreenTime: 45,
            isDailyCheckInAvailable: true,
            apps: [
                AppScreenTime(appName: "Lovable", iconName: "heart.fill", currentMinutes: 30, limitMinutes: 60, isTrackedAutomatically: true),
                AppScreenTime(appName: "Instagram", iconName: "camera.fill", currentMinutes: 45, limitMinutes: 30, isTrackedAutomatically: false),
                AppScreenTime(appName: "Twitter", iconName: "bird.fill", currentMinutes: 15, limitMinutes: 20, isTrackedAutomatically: false),
                AppScreenTime(appName: "YouTube", iconName: "play.rectangle.fill", currentMinutes: 60, limitMinutes: 45, isTrackedAutomatically: false)
            ],
            activeChallengesCount: 3,
            isGardenSetup: true
        )
    }
}
