//
//  SupabaseConfig.swift
//  Startup
//
//  Created by Jeremy Lee on 11/15/25.
//

import Foundation

/// Configuration for Supabase credentials
/// SECURITY: In production, use environment variables or a secure config file
enum SupabaseConfig {
    // MARK: - TODO: Replace with your Supabase project credentials
    // Get these from: https://app.supabase.com/project/_/settings/api

    static let projectURL = "https://your-project-id.supabase.co"
    static let anonKey = "your-anon-public-key-here"

    // MARK: - Validation
    static var isConfigured: Bool {
        return !projectURL.contains("your-project-id") &&
               !anonKey.contains("your-anon-public-key")
    }

    static func validate() throws {
        guard isConfigured else {
            throw SupabaseConfigError.notConfigured
        }
    }
}

enum SupabaseConfigError: Error, LocalizedError {
    case notConfigured

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return """
            Supabase is not configured. Please update SupabaseConfig.swift with your:
            1. Project URL (from Supabase Dashboard > Settings > API)
            2. Anon/Public Key (from Supabase Dashboard > Settings > API)
            """
        }
    }
}
