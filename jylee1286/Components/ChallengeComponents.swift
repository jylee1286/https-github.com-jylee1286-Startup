//
//  ChallengeComponents.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

// MARK: - Challenge Card
struct ChallengeCard: View {
    let challenge: Challenge
    let onAccept: (() -> Void)?
    let onDecline: (() -> Void)?

    var statusColor: Color {
        switch challenge.status {
        case .active:
            return .appMediumGreen
        case .pending:
            return .orange
        case .completed:
            return .appDeepGreen
        case .failed:
            return .red
        }
    }

    var statusIcon: String {
        switch challenge.status {
        case .active:
            return "bolt.fill"
        case .pending:
            return "clock.fill"
        case .completed:
            return "checkmark.circle.fill"
        case .failed:
            return "xmark.circle.fill"
        }
    }

    var statusText: String {
        switch challenge.status {
        case .active:
            return "Active"
        case .pending:
            return "Pending"
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        }
    }

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                // Header with status
                HStack {
                    Image(systemName: statusIcon)
                        .font(.system(size: 16))
                        .foregroundColor(statusColor)

                    Text(statusText)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(statusColor)

                    Spacer()

                    if challenge.isFromFriend, let sender = challenge.senderName {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 12))
                            Text(sender)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(.appEarthBrown)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.appSoftGreen.opacity(0.2))
                        .cornerRadius(8)
                    }
                }

                // Title and Description
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.appDeepGreen)

                    Text(challenge.description)
                        .font(.system(size: 14))
                        .foregroundColor(.appEarthBrown)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Reward and Time Info
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.orange)
                        Text("\(challenge.reward) coins")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.appDeepGreen)
                    }

                    Spacer()

                    if challenge.status == .active || challenge.status == .pending {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 12))
                            Text("\(challenge.daysRemaining)d left")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.appEarthBrown)
                    }
                }

                // Action Buttons (for pending challenges)
                if challenge.status == .pending, let onAccept = onAccept, let onDecline = onDecline {
                    HStack(spacing: 12) {
                        Button(action: onDecline) {
                            Text("Decline")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                        }

                        Button(action: onAccept) {
                            Text("Accept")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.appMediumGreen)
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Challenge Tab Selector
struct ChallengeTabSelector: View {
    enum Tab: String, CaseIterable {
        case active = "Active"
        case received = "Received"
        case past = "Past"
    }

    @Binding var selectedTab: Tab
    let activeChallengesCount: Int
    let receivedChallengesCount: Int
    let pastChallengesCount: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            Text(tab.rawValue)
                                .font(.system(size: 14, weight: .semibold))

                            Text("\(countForTab(tab))")
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(selectedTab == tab ? Color.white.opacity(0.3) : Color.appEarthBrown.opacity(0.2))
                                .cornerRadius(8)
                        }

                        if selectedTab == tab {
                            Rectangle()
                                .fill(Color.white)
                                .frame(height: 2)
                                .transition(.scale)
                        } else {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: 2)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .foregroundColor(selectedTab == tab ? .white : Color.white.opacity(0.6))
                }
            }
        }
        .background(Color.appMediumGreen)
        .cornerRadius(12)
    }

    private func countForTab(_ tab: Tab) -> Int {
        switch tab {
        case .active:
            return activeChallengesCount
        case .received:
            return receivedChallengesCount
        case .past:
            return pastChallengesCount
        }
    }
}

// MARK: - Empty State
struct ChallengesEmptyState: View {
    let message: String
    let iconName: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: iconName)
                .font(.system(size: 60))
                .foregroundColor(.appSoftGreen)

            Text(message)
                .font(.system(size: 16))
                .foregroundColor(.appEarthBrown)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}
