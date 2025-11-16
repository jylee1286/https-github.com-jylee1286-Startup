//
//  RootView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import SwiftUI

struct RootView: View {
    @StateObject private var authManager = AuthenticationManager.shared

    var body: some View {
        Group {
            switch authManager.authState {
            case .unauthenticated:
                WelcomeView()
                    .transition(.opacity)

            case .authenticating:
                LoadingView()
                    .transition(.opacity)

            case .authenticated(let user):
                MainAppView(user: user)
                    .transition(.opacity)

            case .error(let error):
                ErrorView(error: error)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: authManager.authState.id)
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.appMediumGreen)

                Text("Signing in...")
                    .font(.system(size: 16))
                    .foregroundColor(.appEarthBrown)
            }
        }
    }
}

// MARK: - Error View
struct ErrorView: View {
    let error: Error

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)

                Text("Authentication Error")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appDeepGreen)

                Text(error.localizedDescription)
                    .font(.system(size: 14))
                    .foregroundColor(.appEarthBrown)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)

                Button(action: {
                    Task {
                        await AuthenticationManager.shared.checkAuthenticationState()
                    }
                }) {
                    Text("Try Again")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(Color.appMediumGreen)
                        .cornerRadius(12)
                }
                .padding(.top, 20)
            }
        }
    }
}

// MARK: - Main App View
struct MainAppView: View {
    let user: AuthenticatedUser
    @State private var showingProfile = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Main Content (existing ContentView with tabs)
            ContentView()

            // Profile Button
            Button(action: {
                showingProfile = true
            }) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 24))
                    .foregroundColor(.appMediumGreen)
                    .padding()
                    .background(Color.appCardBackground)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .padding()
        }
        .sheet(isPresented: $showingProfile) {
            ProfileSettingsView(user: user)
        }
    }
}

// MARK: - Profile Settings View
struct ProfileSettingsView: View {
    let user: AuthenticatedUser
    @Environment(\.dismiss) var dismiss
    @StateObject private var authManager = AuthenticationManager.shared

    @State private var showDeleteConfirmation = false
    @State private var isDeleting = false

    var body: some View {
        NavigationView {
            List {
                // User Info Section
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.appMediumGreen)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.displayName)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.appDeepGreen)

                            if let email = user.email {
                                Text(email)
                                    .font(.system(size: 14))
                                    .foregroundColor(.appEarthBrown)
                            }

                            Text(user.authMethod.rawValue.capitalized)
                                .font(.system(size: 12))
                                .foregroundColor(.appEarthBrown)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.appSoftGreen.opacity(0.3))
                                .cornerRadius(4)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Auto-Login Section
                Section {
                    Toggle(isOn: Binding(
                        get: { authManager.isAutoLoginEnabled },
                        set: { newValue in
                            try? authManager.setAutoLogin(enabled: newValue)
                        }
                    )) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Auto-Login")
                                .font(.system(size: 16))
                            Text("Automatically sign in when app opens")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }
                    .tint(.appMediumGreen)
                } header: {
                    Text("Preferences")
                }

                // Account Actions
                Section {
                    Button(action: {
                        Task {
                            try? await authManager.signOut()
                            dismiss()
                        }
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Sign Out")
                        }
                        .foregroundColor(.appMediumGreen)
                    }

                    Button(action: {
                        showDeleteConfirmation = true
                    }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Delete Account")
                        }
                        .foregroundColor(.red)
                    }
                } header: {
                    Text("Account")
                }

                // App Info
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("User ID")
                        Spacer()
                        Text(String(user.id.prefix(8)) + "...")
                            .foregroundColor(.secondary)
                            .font(.system(.caption, design: .monospaced))
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog(
                "Delete Account",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete Account", role: .destructive) {
                    deleteAccount()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete your account and all associated data. This action cannot be undone.")
            }
            .overlay {
                if isDeleting {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()

                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(.white)

                            Text("Deleting account...")
                                .foregroundColor(.white)
                        }
                        .padding(32)
                        .background(Color.appDeepGreen)
                        .cornerRadius(16)
                    }
                }
            }
        }
    }

    private func deleteAccount() {
        isDeleting = true

        Task {
            do {
                try await authManager.deleteAccount()
                await MainActor.run {
                    isDeleting = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isDeleting = false
                    // Show error
                    print("Delete account error: \(error)")
                }
            }
        }
    }
}

// MARK: - Authentication State Extension for Equatable
extension AuthenticationState {
    var id: String {
        switch self {
        case .unauthenticated:
            return "unauthenticated"
        case .authenticating:
            return "authenticating"
        case .authenticated(let user):
            return "authenticated_\(user.id)"
        case .error(let error):
            return "error_\(error.localizedDescription)"
        }
    }
}

#Preview {
    RootView()
}
