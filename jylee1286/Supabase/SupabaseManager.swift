//
//  SupabaseManager.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import Foundation
import Supabase

/// Singleton manager for Supabase client
class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        // Load credentials from config
        guard let supabaseURL = URL(string: SupabaseConfig.projectURL) else {
            fatalError("Invalid Supabase URL in SupabaseConfig")
        }

        self.client = SupabaseClient(
            supabaseURL: supabaseURL,
            supabaseKey: SupabaseConfig.anonKey
        )

        // Validate configuration
        do {
            try SupabaseConfig.validate()
            print("✅ Supabase client initialized")
        } catch {
            print("⚠️ Supabase configuration error: \(error.localizedDescription)")
            print("   Please update SupabaseConfig.swift with your project credentials")
        }
    }

    // MARK: - Database Operations

    /// Example: Fetch data from a table
    func fetchUsers() async throws -> [User] {
        let response: [User] = try await client
            .from("users")
            .select()
            .execute()
            .value

        return response
    }

    /// Example: Insert data
    func createUser(_ user: User) async throws {
        try await client
            .from("users")
            .insert(user)
            .execute()
    }

    /// Example: Update data
    func updateUser(id: String, updates: [String: Any]) async throws {
        try await client
            .from("users")
            .update(updates)
            .eq("id", value: id)
            .execute()
    }

    /// Example: Delete data
    func deleteUser(id: String) async throws {
        try await client
            .from("users")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Authentication (if using Supabase Auth)

    func signUp(email: String, password: String) async throws {
        try await client.auth.signUp(
            email: email,
            password: password
        )
    }

    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(
            email: email,
            password: password
        )
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    func getCurrentUser() -> User? {
        return client.auth.currentUser
    }

    // MARK: - Storage (if using Supabase Storage)

    func uploadFile(bucket: String, path: String, data: Data) async throws {
        try await client.storage
            .from(bucket)
            .upload(
                path: path,
                file: data
            )
    }

    func downloadFile(bucket: String, path: String) async throws -> Data {
        return try await client.storage
            .from(bucket)
            .download(path: path)
    }
}

// MARK: - Example User Model
struct User: Codable {
    let id: String?
    let email: String?
    let displayName: String?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName = "display_name"
        case createdAt = "created_at"
    }
}
