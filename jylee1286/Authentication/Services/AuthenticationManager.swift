//
//  AuthenticationManager.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import Foundation
import AuthenticationServices
import CloudKit
import Combine
import UIKit

/// Main authentication manager handling all authentication methods
@MainActor
class AuthenticationManager: NSObject, ObservableObject {
    static let shared = AuthenticationManager()

    // MARK: - Published Properties
    @Published var authState: AuthenticationState = .unauthenticated
    @Published var currentUser: AuthenticatedUser?
    @Published var isAutoLoginEnabled: Bool = false

    // MARK: - Private Properties
    private let keychain = KeychainHelper.shared
    private let userService = UserService()
    private var authContinuation: CheckedContinuation<ASAuthorization, Error>?

    // MARK: - Initialization
    private override init() {
        super.init()
        Task {
            await checkAuthenticationState()
        }
    }

    // MARK: - Authentication State
    var isAuthenticated: Bool {
        if case .authenticated = authState {
            return true
        }
        return false
    }

    /// Checks for existing authentication and auto-login
    func checkAuthenticationState() async {
        print("🔐 Checking authentication state...")

        // Check if user has enabled auto-login
        isAutoLoginEnabled = UserDefaults.standard.bool(forKey: "auto_login_enabled")

        if isAutoLoginEnabled {
            // Try to load saved credentials and auto-login
            await attemptAutoLogin()
        } else {
            // Check if there's a current session without auto-login
            if let user = try? keychain.load(key: KeychainHelper.Keys.currentUser, as: AuthenticatedUser.self) {
                currentUser = user
                authState = .authenticated(user)
                print("✅ Found existing session for: \(user.displayName)")
            } else {
                authState = .unauthenticated
                print("⚠️ No existing authentication found")
            }
        }
    }

    /// Attempts auto-login using saved credentials
    private func attemptAutoLogin() async {
        do {
            guard let savedCreds = try? keychain.load(
                key: KeychainHelper.Keys.savedCredentials,
                as: StoredCredentials.self
            ) else {
                print("⚠️ No saved credentials found")
                authState = .unauthenticated
                return
            }

            print("🔄 Attempting auto-login with \(savedCreds.authMethod.rawValue)...")

            switch savedCreds.authMethod {
            case .usernamePassword:
                // For username/password, we already have the session
                if let user = try? keychain.load(key: KeychainHelper.Keys.currentUser, as: AuthenticatedUser.self) {
                    currentUser = user
                    authState = .authenticated(user)
                    print("✅ Auto-login successful (username/password)")
                }

            case .apple:
                // For Apple, check if credential is still valid
                let provider = ASAuthorizationAppleIDProvider()
                let state = try await provider.credentialState(forUserID: savedCreds.userId)

                if state == .authorized {
                    if let user = try? keychain.load(key: KeychainHelper.Keys.currentUser, as: AuthenticatedUser.self) {
                        currentUser = user
                        authState = .authenticated(user)
                        print("✅ Auto-login successful (Apple)")
                    }
                } else {
                    print("⚠️ Apple credential no longer valid")
                    try await signOut()
                }

            case .google:
                // Google Sign In will handle credential restoration
                // Implementation depends on Google Sign In SDK
                if let user = try? keychain.load(key: KeychainHelper.Keys.currentUser, as: AuthenticatedUser.self) {
                    currentUser = user
                    authState = .authenticated(user)
                    print("✅ Auto-login successful (Google)")
                }
            }

        } catch {
            print("❌ Auto-login failed: \(error.localizedDescription)")
            authState = .unauthenticated
        }
    }

    // MARK: - Sign Up
    /// Signs up a new user with username and password
    func signUp(username: String, email: String?, password: String, displayName: String) async throws {
        authState = .authenticating

        // Validate inputs
        try PasswordValidator.validatePassword(password)
        if let email = email {
            try EmailValidator.validateEmail(email)
        }

        // Check if username already exists
        if try await usernameExists(username) {
            authState = .unauthenticated
            throw AuthenticationError.userAlreadyExists
        }

        // Create user credentials
        let credentials = try UserCredentials(username: username, password: password)

        // Generate unique user ID
        let userId = "user_\(UUID().uuidString)"

        // Save credentials to Keychain
        try keychain.save(credentials, forKey: KeychainHelper.Keys.passwordPrefix + username)

        // Create authenticated user
        let user = AuthenticatedUser(
            id: userId,
            email: email,
            displayName: displayName,
            authMethod: .usernamePassword
        )

        // Save to Keychain
        try keychain.save(user, forKey: KeychainHelper.Keys.currentUser)

        // Create user in CloudKit
        _ = try await userService.createUser(displayName: displayName, coins: 0, streak: 0)

        currentUser = user
        authState = .authenticated(user)

        print("✅ Sign up successful: \(displayName)")
    }

    // MARK: - Sign In
    /// Signs in with username and password
    func signIn(username: String, password: String) async throws {
        authState = .authenticating

        // Load stored credentials
        guard let storedCreds = try? keychain.load(
            key: KeychainHelper.Keys.passwordPrefix + username,
            as: UserCredentials.self
        ) else {
            authState = .unauthenticated
            throw AuthenticationError.userNotFound
        }

        // Verify password
        guard storedCreds.verifyPassword(password) else {
            authState = .unauthenticated
            throw AuthenticationError.invalidCredentials
        }

        // Load user data
        guard let user = try? keychain.load(
            key: KeychainHelper.Keys.currentUser,
            as: AuthenticatedUser.self
        ) else {
            // Create user object if missing
            let user = AuthenticatedUser(
                id: "user_\(username.hashValue)",
                email: nil,
                displayName: username,
                authMethod: .usernamePassword
            )
            try keychain.save(user, forKey: KeychainHelper.Keys.currentUser)
            currentUser = user
            authState = .authenticated(user)
            return
        }

        currentUser = user
        authState = .authenticated(user)

        print("✅ Sign in successful: \(user.displayName)")
    }

    /// Signs in with Apple
    func signInWithApple() async throws {
        authState = .authenticating

        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()

        // Wait for authorization
        do {
            let authorization = try await withCheckedThrowingContinuation { continuation in
                self.authContinuation = continuation
            }

            try await handleAppleAuthorization(authorization)
        } catch {
            authState = .error(error)
            throw AuthenticationError.appleSignInFailed(error)
        }
    }

    private func handleAppleAuthorization(_ authorization: ASAuthorization) async throws {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            throw AuthenticationError.appleSignInFailed(NSError(domain: "Invalid credential", code: -1))
        }

        let userIdentifier = appleIDCredential.user
        var displayName = "Apple User"

        if let fullName = appleIDCredential.fullName {
            let givenName = fullName.givenName ?? ""
            let familyName = fullName.familyName ?? ""
            displayName = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespaces)
            if displayName.isEmpty {
                displayName = "Apple User"
            }
        }

        let email = appleIDCredential.email

        // Create authenticated user
        let user = AuthenticatedUser(
            id: userIdentifier,
            email: email,
            displayName: displayName,
            authMethod: .apple
        )

        // Save to Keychain
        try keychain.save(user, forKey: KeychainHelper.Keys.currentUser)
        try keychain.save(userIdentifier, forKey: KeychainHelper.Keys.appleUserIdentifier)

        // Create or update user in CloudKit
        _ = try await userService.createUser(displayName: displayName, coins: 0, streak: 0)

        currentUser = user
        authState = .authenticated(user)

        print("✅ Apple Sign In successful: \(displayName)")
    }

    /// Signs in with Google
    /// NOTE: Requires GoogleSignIn SDK to be added
    func signInWithGoogle() async throws {
        authState = .authenticating

        // TODO: Implement Google Sign In
        // This requires adding GoogleSignIn SDK via Swift Package Manager
        // See GOOGLE_SIGNIN_SETUP.md for instructions

        /*
         Example implementation:

         guard let presentingViewController = await UIApplication.shared.windows.first?.rootViewController else {
             throw AuthenticationError.googleSignInFailed(NSError(domain: "No presenting VC", code: -1))
         }

         let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController)
         let user = result.user

         let userId = user.userID ?? UUID().uuidString
         let displayName = user.profile?.name ?? "Google User"
         let email = user.profile?.email

         let authenticatedUser = AuthenticatedUser(
             id: userId,
             email: email,
             displayName: displayName,
             authMethod: .google
         )

         try keychain.save(authenticatedUser, forKey: KeychainHelper.Keys.currentUser)
         try keychain.save(userId, forKey: KeychainHelper.Keys.googleUserIdentifier)

         _ = try await userService.createUser(displayName: displayName, coins: 0, streak: 0)

         currentUser = authenticatedUser
         authState = .authenticated(authenticatedUser)

         print("✅ Google Sign In successful: \(displayName)")
         */

        throw AuthenticationError.googleSignInFailed(
            NSError(domain: "Google Sign In not yet configured. See GOOGLE_SIGNIN_SETUP.md", code: -1)
        )
    }

    // MARK: - Sign Out
    /// Signs out the current user
    func signOut() async throws {
        guard let user = currentUser else { return }

        print("🔓 Signing out: \(user.displayName)")

        // Clear current user
        try keychain.delete(key: KeychainHelper.Keys.currentUser)

        // Clear saved credentials if not auto-login
        if !isAutoLoginEnabled {
            try? keychain.delete(key: KeychainHelper.Keys.savedCredentials)
        }

        // Sign out from provider-specific services
        switch user.authMethod {
        case .usernamePassword:
            // No additional action needed
            break

        case .apple:
            // Apple doesn't require explicit sign out
            break

        case .google:
            // TODO: Sign out from Google
            // GIDSignIn.sharedInstance.signOut()
            break
        }

        currentUser = nil
        authState = .unauthenticated

        print("✅ Sign out successful")
    }

    // MARK: - Auto-Login
    /// Enables or disables auto-login
    func setAutoLogin(enabled: Bool) throws {
        isAutoLoginEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "auto_login_enabled")

        if enabled, let user = currentUser {
            // Save credentials for auto-login
            let savedCreds = StoredCredentials(
                userId: user.id,
                authMethod: user.authMethod,
                username: user.authMethod == .usernamePassword ? user.displayName : nil
            )
            try keychain.save(savedCreds, forKey: KeychainHelper.Keys.savedCredentials)
            print("✅ Auto-login enabled")
        } else {
            // Remove saved credentials
            try? keychain.delete(key: KeychainHelper.Keys.savedCredentials)
            print("✅ Auto-login disabled")
        }
    }

    // MARK: - Delete Account
    /// Deletes the user's account and all data
    func deleteAccount() async throws {
        guard let user = currentUser else {
            throw AuthenticationError.notAuthenticated
        }

        print("🗑 Deleting account: \(user.displayName)")

        // Delete user from CloudKit
        try await userService.deleteUser(userID: user.id)

        // Clear all Keychain data
        try keychain.clearAll()

        // Clear UserDefaults
        UserDefaults.standard.removeObject(forKey: "auto_login_enabled")

        currentUser = nil
        authState = .unauthenticated

        print("✅ Account deleted successfully")
    }

    // MARK: - Helper Methods
    private func usernameExists(_ username: String) async throws -> Bool {
        return keychain.exists(key: KeychainHelper.Keys.passwordPrefix + username)
    }

    /// Gets the current user ID for CloudKit operations
    func getCurrentUserID() async throws -> String {
        guard let user = currentUser else {
            throw AuthenticationError.notAuthenticated
        }
        return user.id
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension AuthenticationManager: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        Task { @MainActor in
            authContinuation?.resume(returning: authorization)
            authContinuation = nil
        }
    }

    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        Task { @MainActor in
            authContinuation?.resume(throwing: error)
            authContinuation = nil
        }
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding
extension AuthenticationManager: ASAuthorizationControllerPresentationContextProviding {
    nonisolated func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // Get the first window from the main actor
        return MainActor.assumeIsolated {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first(where: { $0.isKeyWindow }) else {
                // Return a new window with the first available scene
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    return UIWindow(windowScene: scene)
                }
                // Fallback: this should rarely happen
                fatalError("No valid window scene found for Apple Sign In")
            }
            return window
        }
    }
}
