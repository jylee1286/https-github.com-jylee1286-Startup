//
//  WelcomeView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var showSignUp = false
    @State private var showSignIn = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.appLightYellow, Color.appSoftGreen.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // App Logo and Title
                VStack(spacing: 16) {
                    Image(systemName: "leaf.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.appMediumGreen)

                    Text("ZenFocus")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.appDeepGreen)

                    Text("Find balance in your digital life")
                        .font(.system(size: 16))
                        .foregroundColor(.appEarthBrown)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                // Auth Buttons
                VStack(spacing: 16) {
                    // Sign in with Apple
                    SignInWithAppleButton(
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            Task {
                                do {
                                    try await authManager.signInWithApple()
                                } catch {
                                    print("Apple Sign In error: \(error)")
                                }
                            }
                        }
                    )
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .cornerRadius(12)

                    // Sign in with Google
                    Button(action: {
                        Task {
                            do {
                                try await authManager.signInWithGoogle()
                            } catch {
                                print("Google Sign In error: \(error)")
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "globe")
                                .font(.system(size: 20))

                            Text("Continue with Google")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.red)
                        .cornerRadius(12)
                    }

                    // Divider
                    HStack {
                        Rectangle()
                            .fill(Color.appEarthBrown.opacity(0.3))
                            .frame(height: 1)

                        Text("or")
                            .font(.system(size: 14))
                            .foregroundColor(.appEarthBrown)
                            .padding(.horizontal, 12)

                        Rectangle()
                            .fill(Color.appEarthBrown.opacity(0.3))
                            .frame(height: 1)
                    }
                    .padding(.vertical, 8)

                    // Email/Password Sign Up
                    Button(action: {
                        showSignUp = true
                    }) {
                        Text("Create Account")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.appMediumGreen)
                            .cornerRadius(12)
                    }

                    // Sign In Link
                    Button(action: {
                        showSignIn = true
                    }) {
                        HStack(spacing: 4) {
                            Text("Already have an account?")
                                .foregroundColor(.appEarthBrown)

                            Text("Sign In")
                                .foregroundColor(.appMediumGreen)
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 14))
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView()
        }
        .sheet(isPresented: $showSignIn) {
            SignInView()
        }
    }
}

#Preview {
    WelcomeView()
}
