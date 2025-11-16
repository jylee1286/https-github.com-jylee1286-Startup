//
//  KeychainHelper.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import Foundation
import Security

/// Helper class for securely storing and retrieving data from the Keychain
class KeychainHelper {
    static let shared = KeychainHelper()

    private let serviceName = "com.yourcompany.ZenFocus"

    private init() {}

    // MARK: - Save
    /// Saves data to the Keychain
    func save(_ data: Data, forKey key: String) throws {
        // Delete any existing item first
        try? delete(key: key)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            print("❌ Keychain save failed with status: \(status)")
            throw KeychainError.saveFailed(status)
        }

        print("✅ Keychain saved: \(key)")
    }

    /// Saves a Codable object to the Keychain
    func save<T: Codable>(_ object: T, forKey key: String) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(object)
        try save(data, forKey: key)
    }

    /// Saves a string to the Keychain
    func save(_ string: String, forKey key: String) throws {
        guard let data = string.data(using: .utf8) else {
            throw KeychainError.invalidData
        }
        try save(data, forKey: key)
    }

    // MARK: - Load
    /// Loads data from the Keychain
    func load(key: String) throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                throw KeychainError.itemNotFound
            }
            print("❌ Keychain load failed with status: \(status)")
            throw KeychainError.loadFailed(status)
        }

        guard let data = result as? Data else {
            throw KeychainError.invalidData
        }

        print("✅ Keychain loaded: \(key)")
        return data
    }

    /// Loads a Codable object from the Keychain
    func load<T: Codable>(key: String, as type: T.Type) throws -> T {
        let data = try load(key: key)
        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }

    /// Loads a string from the Keychain
    func loadString(key: String) throws -> String {
        let data = try load(key: key)
        guard let string = String(data: data, encoding: .utf8) else {
            throw KeychainError.invalidData
        }
        return string
    }

    // MARK: - Delete
    /// Deletes an item from the Keychain
    func delete(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            print("❌ Keychain delete failed with status: \(status)")
            throw KeychainError.deleteFailed(status)
        }

        print("✅ Keychain deleted: \(key)")
    }

    // MARK: - Check Existence
    /// Checks if an item exists in the Keychain
    func exists(key: String) -> Bool {
        do {
            _ = try load(key: key)
            return true
        } catch {
            return false
        }
    }

    // MARK: - Clear All
    /// Clears all items for this service from the Keychain
    func clearAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            print("❌ Keychain clear all failed with status: \(status)")
            throw KeychainError.deleteFailed(status)
        }

        print("✅ Keychain cleared all items")
    }
}

// MARK: - Keychain Error
enum KeychainError: Error, LocalizedError {
    case saveFailed(OSStatus)
    case loadFailed(OSStatus)
    case deleteFailed(OSStatus)
    case itemNotFound
    case invalidData

    var errorDescription: String? {
        switch self {
        case .saveFailed(let status):
            return "Failed to save to Keychain (status: \(status))"
        case .loadFailed(let status):
            return "Failed to load from Keychain (status: \(status))"
        case .deleteFailed(let status):
            return "Failed to delete from Keychain (status: \(status))"
        case .itemNotFound:
            return "Item not found in Keychain"
        case .invalidData:
            return "Invalid data format"
        }
    }
}

// MARK: - Keychain Keys
extension KeychainHelper {
    enum Keys {
        static let currentUser = "current_user"
        static let savedCredentials = "saved_credentials"
        static let appleUserIdentifier = "apple_user_identifier"
        static let googleUserIdentifier = "google_user_identifier"
        static let passwordPrefix = "password_" // Append username
        static let autoLoginEnabled = "auto_login_enabled"
    }
}
