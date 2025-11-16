//
//  SignUpView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var authManager = AuthenticationManager.shared

    @State private var username = ""
    @State private var email = ""
    @State private var displayName = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var saveLogin = true

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showPassword = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "person.crop.circle.fill.badge.plus")
                                .font(.system(size: 60))
                                .foregroundColor(.appMediumGreen)

                            Text("Create Account")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.appDeepGreen)

                            Text("Join ZenFocus today")
                                .font(.system(size: 14))
                                .foregroundColor(.appEarthBrown)
                        }
                        .padding(.top, 32)

                        // Form
                        VStack(spacing: 16) {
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

                            // Display Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Display Name")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.appDeepGreen)

                                TextField("Enter your name", text: $displayName)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }

                            // Email (Optional)
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Email")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.appDeepGreen)

                                    Text("(Optional)")
                                        .font(.system(size: 12))
                                        .foregroundColor(.appEarthBrown)
                                }

                                TextField("Enter email", text: $email)
                                    .textFieldStyle(CustomTextFieldStyle())
                                    .textInputAutocapitalization(.never)
                                    .keyboardType(.emailAddress)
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

                                Text("At least 8 characters with letters and numbers")
                                    .font(.system(size: 12))
                                    .foregroundColor(.appEarthBrown)
                            }

                            // Confirm Password
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.appDeepGreen)

                                SecureField("Confirm password", text: $confirmPassword)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }

                            // Save Login Toggle
                            Toggle(isOn: $saveLogin) {
                                Text("Remember me and auto-login")
                                    .font(.system(size: 14))
                                    .foregroundColor(.appDeepGreen)
                            }
                            .tint(.appMediumGreen)
                            .padding(.top, 8)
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

                        // Sign Up Button
                        Button(action: signUp) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Sign Up")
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
        !username.isEmpty &&
        !displayName.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        password == confirmPassword &&
        password.count >= 8
    }

    private func signUp() {
        errorMessage = nil
        isLoading = true

        Task {
            do {
                try await authManager.signUp(
                    username: username,
                    email: email.isEmpty ? nil : email,
                    password: password,
                    displayName: displayName
                )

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

// MARK: - Custom Text Field Style
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.appMediumGreen.opacity(0.3), lineWidth: 1)
            )
    }
}

#Preview {
    SignUpView()
}
