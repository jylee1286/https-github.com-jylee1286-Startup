//
//  DashboardComponents.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

// MARK: - Card Container
struct CardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let iconName: String
    let accessibilityLabel: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: iconName)
                .font(.system(size: 24))
                .foregroundColor(.appMediumGreen)
                .accessibilityLabel(accessibilityLabel)

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.appDeepGreen)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.appEarthBrown)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Progress Bar
struct ProgressBar: View {
    let progress: Double
    let height: CGFloat
    let backgroundColor: Color
    let foregroundColor: Color

    init(progress: Double, height: CGFloat = 12, backgroundColor: Color = Color.gray.opacity(0.2), foregroundColor: Color = Color.appMediumGreen) {
        self.progress = progress
        self.height = height
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(backgroundColor)

                RoundedRectangle(cornerRadius: height / 2)
                    .fill(foregroundColor)
                    .frame(width: geometry.size.width * CGFloat(max(0, min(progress, 1.0))))
            }
        }
        .frame(height: height)
    }
}

// MARK: - Primary Button
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(isDisabled ? Color.gray : Color.appMediumGreen)
                .cornerRadius(12)
        }
        .disabled(isDisabled)
        .accessibilityLabel(title)
    }
}

// MARK: - Secondary Button
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.appMediumGreen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.appSoftGreen.opacity(0.2))
                .cornerRadius(12)
        }
        .accessibilityLabel(title)
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appDeepGreen)

            Rectangle()
                .fill(Color.appMediumGreen.opacity(0.3))
                .frame(height: 2)
                .frame(width: 40)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
