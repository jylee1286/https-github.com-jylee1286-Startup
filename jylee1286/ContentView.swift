//
//  ContentView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

enum Tab: String, CaseIterable {
    case dashboard = "Dashboard"
    case garden = "Garden"
    case social = "Social"
    case profile = "Profile"

    var icon: String {
        switch self {
        case .dashboard: return "chart.bar.fill"
        case .garden: return "leaf.fill"
        case .social: return "person.2.fill"
        case .profile: return "person.circle.fill"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: Tab = .dashboard

    var body: some View {
        VStack(spacing: 0) {
            // Custom Top Navigation
            HStack(spacing: 0) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedTab = tab
                        }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 20))
                            Text(tab.rawValue)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(selectedTab == tab ? .appDeepGreen : .appEarthBrown)
                        .background(
                            selectedTab == tab ? Color.appSoftGreen.opacity(0.3) : Color.clear
                        )
                    }
                }
            }
            .background(Color.appCream)
            .overlay(
                Rectangle()
                    .fill(Color.appMediumGreen)
                    .frame(height: 2),
                alignment: .bottom
            )

            // Content View
            ZStack {
                switch selectedTab {
                case .dashboard:
                    DashboardView()
                case .garden:
                    GardenView()
                case .social:
                    SocialView()
                case .profile:
                    ProfileView()
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    ContentView()
}
