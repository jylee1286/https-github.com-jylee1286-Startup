//
//  SignInView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import SwiftUI

struct SignInView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var authManager = AuthenticationManager.shared

    @State private var username = ""
    @State private var password = ""
    @State private var saveLogin = true

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showPassword = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.appMediumGreen)

                            Text("Welcome Back")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.appDeepGreen)

                            Text("Sign in to continue")
                                .font(.system(size: 14))
                                .foregroundColor(.appEarthBrown)
                        }
                        .padding(.top, 60)

                        // Form
                        VStack(spacing: 20) {
                            // Username
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Username")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.appDeepGreen)

                                TextField("Enter username", text: $username)
                                    .textFieldStyle(CustomTextFieldStyle())
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                            }

                            // Password
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.appDeepGreen)

                                HStack {
                                    if showPassword {
                                        TextField("Enter password", text: $password)
                                    } else {
                                        SecureField("Enter password", text: $password)
                                    }

                                    Button(action: { showPassword.toggle() }) {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.appEarthBrown)
                                    }
                                }
                                .textFieldStyle(CustomTextFieldStyle())
                            }

                            // Save Login Toggle
                            Toggle(isOn: $saveLogin) {
                                Text("Remember me and auto-login")
                                    .font(.system(size: 14))
                                    .foregroundColor(.appDeepGreen)
                            }
                            .tint(.appMediumGreen)
                        }
                        .padding(.horizontal, 32)

                        // Error Message
                        if let errorMessage = errorMessage {
                            Text(errorMessage)
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }

                        // Sign In Button
                        Button(action: signIn) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Sign In")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(isFormValid ? Color.appMediumGreen : Color.gray)
                        .cornerRadius(12)
                        .padding(.horizontal, 32)
                        .disabled(!isFormValid || isLoading)

                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appMediumGreen)
                }
            }
        }
    }

    private var isFormValid: Bool {
        !username.isEmpty && !password.isEmpty
    }

    private func signIn() {
        errorMessage = nil
        isLoading = true

        Task {
            do {
                try await authManager.signIn(username: username, password: password)

                // Set auto-login preference
                try authManager.setAutoLogin(enabled: saveLogin)

                await MainActor.run {
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    SignInView()
}
