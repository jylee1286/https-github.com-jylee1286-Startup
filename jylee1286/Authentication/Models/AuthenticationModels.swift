//
//  AuthenticationModels.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import Foundation

// MARK: - Authentication Method
enum AuthenticationMethod: String, Codable {
    case usernamePassword = "username_password"
    case apple = "apple"
    case google = "google"
}

// MARK: - Authentication State
enum AuthenticationState {
    case unauthenticated
    case authenticating
    case authenticated(AuthenticatedUser)
    case error(Error)
}

// MARK: - Authenticated User
struct AuthenticatedUser: Codable {
    let id: String
    let email: String?
    let displayName: String
    let authMethod: AuthenticationMethod
    let createdAt: Date
    let lastLoginAt: Date

    init(id: String, email: String?, displayName: String, authMethod: AuthenticationMethod) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.authMethod = authMethod
        self.createdAt = Date()
        self.lastLoginAt = Date()
    }
}

// MARK: - User Credentials (for username/password)
struct UserCredentials: Codable {
    let username: String
    let passwordHash: String
    let salt: String

    init(username: String, password: String) throws {
        self.username = username

        // Generate salt
        let saltData = Data((0..<32).map { _ in UInt8.random(in: 0...255) })
        self.salt = saltData.base64EncodedString()

        // Hash password with salt
        self.passwordHash = try Self.hashPassword(password, salt: self.salt)
    }

    static func hashPassword(_ password: String, salt: String) throws -> String {
        guard let passwordData = password.data(using: .utf8),
              let saltData = Data(base64Encoded: salt) else {
            throw AuthenticationError.invalidCredentials
        }

        var combined = passwordData
        combined.append(saltData)

        // Simple hash for demo - in production use proper hashing like bcrypt or Argon2
        let hash = combined.sha256()
        return hash.base64EncodedString()
    }

    func verifyPassword(_ password: String) -> Bool {
        guard let hashedInput = try? Self.hashPassword(password, salt: salt) else {
            return false
        }
        return hashedInput == passwordHash
    }
}

// MARK: - Login Credentials Storage
struct StoredCredentials: Codable {
    let userId: String
    let authMethod: AuthenticationMethod
    let savedAt: Date

    // For username/password only
    let username: String?

    init(userId: String, authMethod: AuthenticationMethod, username: String? = nil) {
        self.userId = userId
        self.authMethod = authMethod
        self.username = username
        self.savedAt = Date()
    }
}

// MARK: - Authentication Error
enum AuthenticationError: Error, LocalizedError {
    case notAuthenticated
    case invalidCredentials
    case userAlreadyExists
    case userNotFound
    case weakPassword
    case invalidEmail
    case appleSignInFailed(Error)
    case googleSignInFailed(Error)
    case keychainError
    case networkError
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You are not signed in. Please sign in to continue."
        case .invalidCredentials:
            return "Invalid username or password."
        case .userAlreadyExists:
            return "An account with this username already exists."
        case .userNotFound:
            return "No account found with these credentials."
        case .weakPassword:
            return "Password must be at least 8 characters long."
        case .invalidEmail:
            return "Please enter a valid email address."
        case .appleSignInFailed(let error):
            return "Apple Sign In failed: \(error.localizedDescription)"
        case .googleSignInFailed(let error):
            return "Google Sign In failed: \(error.localizedDescription)"
        case .keychainError:
            return "Failed to access secure storage."
        case .networkError:
            return "Network connection error. Please check your connection."
        case .unknown(let error):
            return "An error occurred: \(error.localizedDescription)"
        }
    }
}

// MARK: - Data Extension for SHA256
extension Data {
    func sha256() -> Data {
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        self.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(self.count), &hash)
        }
        return Data(hash)
    }
}

import CommonCrypto

// MARK: - Password Validation
struct PasswordValidator {
    static func isValid(_ password: String) -> Bool {
        // At least 8 characters
        guard password.count >= 8 else { return false }

        // Contains at least one number
        let numberRegex = ".*[0-9]+.*"
        let numberTest = NSPredicate(format: "SELF MATCHES %@", numberRegex)

        // Contains at least one letter
        let letterRegex = ".*[A-Za-z]+.*"
        let letterTest = NSPredicate(format: "SELF MATCHES %@", letterRegex)

        return numberTest.evaluate(with: password) && letterTest.evaluate(with: password)
    }

    static func validatePassword(_ password: String) throws {
        guard !password.isEmpty else {
            throw AuthenticationError.weakPassword
        }

        guard password.count >= 8 else {
            throw AuthenticationError.weakPassword
        }

        guard isValid(password) else {
            throw AuthenticationError.weakPassword
        }
    }
}

// MARK: - Email Validation
struct EmailValidator {
    static func isValid(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailTest = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailTest.evaluate(with: email)
    }

    static func validateEmail(_ email: String) throws {
        guard !email.isEmpty && isValid(email) else {
            throw AuthenticationError.invalidEmail
        }
    }
}
