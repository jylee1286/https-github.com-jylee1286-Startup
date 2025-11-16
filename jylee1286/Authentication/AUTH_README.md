# ZenFocus Authentication System

## 📋 Overview

Complete authentication system supporting three sign-in methods:
- **Username/Password** - Traditional email/password authentication
- **Sign in with Apple** - Native Apple ID authentication
- **Google Sign In** - Google account authentication

## ✨ Features

- ✅ Multi-method authentication (Username/Password, Apple, Google)
- ✅ Secure credential storage using Keychain
- ✅ Auto-login functionality
- ✅ Session management
- ✅ User profile management
- ✅ Account deletion
- ✅ CloudKit integration for user data
- ✅ Password validation and hashing
- ✅ Email validation
- ✅ Beautiful SwiftUI interface

## 🗂 Project Structure

```
Authentication/
├── README.md                           # This file
├── GOOGLE_SIGNIN_SETUP.md             # Google Sign In setup guide
│
├── Models/
│   └── AuthenticationModels.swift      # Auth models and validation
│
├── Services/
│   ├── KeychainHelper.swift            # Secure credential storage
│   └── AuthenticationManager.swift     # Main authentication service
│
└── Views/
    ├── RootView.swift                  # Auth state management
    ├── WelcomeView.swift               # Landing page
    ├── SignUpView.swift                # Sign up form
    ├── SignInView.swift                # Sign in form
    └── ProfileSettingsView.swift       # User profile (in RootView.swift)
```

## 🚀 Quick Start

### 1. Enable Sign in with Apple

In Xcode:
1. Select your target
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **Sign in with Apple**

### 2. Configure Google Sign In (Optional)

Follow the detailed guide in [`GOOGLE_SIGNIN_SETUP.md`](./GOOGLE_SIGNIN_SETUP.md)

### 3. Run the App

The app will automatically show the Welcome screen on first launch.

## 🔐 Authentication Flow

### First Time Users

```
App Launch
    ↓
RootView checks auth state
    ↓
No existing session
    ↓
WelcomeView displayed
    ↓
User selects auth method
    ↓
Sign Up/Sign In
    ↓
Authenticated
    ↓
Main App (ContentView)
```

### Returning Users with Auto-Login

```
App Launch
    ↓
RootView checks auth state
    ↓
Auto-login enabled + valid credentials
    ↓
Automatically authenticate
    ↓
Main App (ContentView)
```

### Returning Users without Auto-Login

```
App Launch
    ↓
RootView checks auth state
    ↓
Existing session found
    ↓
Load session
    ↓
Main App (ContentView)
```

## 💾 Data Storage

### Keychain Storage
Securely stores:
- User credentials (hashed passwords)
- Current user session
- Auto-login preferences
- Provider-specific tokens (Apple, Google)

### UserDefaults
Stores:
- Auto-login enabled flag

### CloudKit
Stores:
- User profile data
- Coins, streaks, challenges
- Screen time data
- All app-specific user data

## 🎨 User Interface

### WelcomeView
- App branding
- Sign in with Apple button
- Sign in with Google button
- Create Account button
- Sign In link

### SignUpView
- Username input
- Display name input
- Email input (optional)
- Password input with validation
- Confirm password
- Auto-login toggle
- Form validation
- Error handling

### SignInView
- Username input
- Password input
- Auto-login toggle
- Error handling

### ProfileSettingsView
- User information display
- Auto-login toggle
- Sign out button
- Delete account button
- App version info

## 🔑 Authentication Methods

### Username/Password

**Sign Up:**
```swift
try await AuthenticationManager.shared.signUp(
    username: "johndoe",
    email: "john@example.com",
    password: "SecurePass123",
    displayName: "John Doe"
)
```

**Sign In:**
```swift
try await AuthenticationManager.shared.signIn(
    username: "johndoe",
    password: "SecurePass123"
)
```

**Password Requirements:**
- Minimum 8 characters
- At least one letter
- At least one number

### Sign in with Apple

```swift
try await AuthenticationManager.shared.signInWithApple()
```

**Features:**
- Native iOS integration
- Automatic credential management
- Privacy-focused
- Email optional

### Google Sign In

```swift
try await AuthenticationManager.shared.signInWithGoogle()
```

**Setup Required:**
- See `GOOGLE_SIGNIN_SETUP.md`
- Google Cloud Console configuration
- OAuth 2.0 Client ID

## 🔄 Session Management

### Auto-Login

Enable auto-login:
```swift
try AuthenticationManager.shared.setAutoLogin(enabled: true)
```

Disable auto-login:
```swift
try AuthenticationManager.shared.setAutoLogin(enabled: false)
```

### Check Authentication State

```swift
let authManager = AuthenticationManager.shared

if authManager.isAuthenticated {
    // User is signed in
    let user = authManager.currentUser
}
```

### Sign Out

```swift
try await AuthenticationManager.shared.signOut()
```

### Delete Account

```swift
try await AuthenticationManager.shared.deleteAccount()
```

**Warning:** This permanently deletes:
- User account
- All CloudKit data
- All local credentials
- Cannot be undone

## 🔒 Security

### Password Hashing
- SHA-256 hashing with salt
- Unique salt per user
- Stored securely in Keychain

### Credential Storage
- All sensitive data in Keychain
- iOS Keychain encryption
- Automatic sync across devices (if iCloud Keychain enabled)

### Token Management
- Provider tokens stored securely
- Automatic token refresh (where applicable)
- Tokens cleared on sign out

### Data Scoping
All CloudKit operations automatically scoped to authenticated user:
```swift
// In CloudKitManager
func getCurrentUserID() async throws -> String {
    return try await AuthenticationManager.shared.getCurrentUserID()
}
```

## 🎯 Integration with Existing Code

### Using AuthenticationManager

In your ViewModels:
```swift
@MainActor
class MyViewModel: ObservableObject {
    private let authManager = AuthenticationManager.shared

    func loadUserData() async {
        guard authManager.isAuthenticated else {
            // User not signed in
            return
        }

        // Safe to proceed - user is authenticated
        let userId = authManager.currentUser?.id
    }
}
```

### CloudKit Integration

All existing CloudKit services automatically use authenticated user:
```swift
// UserService automatically gets current user ID
let userService = UserService()
let user = try await userService.fetchCurrentUser()
```

## 📱 UI Components

### Observing Auth State

```swift
struct MyView: View {
    @StateObject private var authManager = AuthenticationManager.shared

    var body: some View {
        VStack {
            if authManager.isAuthenticated {
                Text("Welcome, \(authManager.currentUser?.displayName ?? "")")
            } else {
                Text("Please sign in")
            }
        }
    }
}
```

### Handling Auth Errors

```swift
do {
    try await authManager.signIn(username: username, password: password)
} catch let error as AuthenticationError {
    switch error {
    case .invalidCredentials:
        showError("Invalid username or password")
    case .userNotFound:
        showError("Account not found")
    default:
        showError(error.localizedDescription)
    }
}
```

## 🧪 Testing

### Test Accounts

For development/testing, you can create test accounts:

```swift
// Create test user
try await authManager.signUp(
    username: "testuser",
    email: "test@example.com",
    password: "TestPass123",
    displayName: "Test User"
)
```

### Reset Authentication

To test fresh install:
```swift
// In development only
try KeychainHelper.shared.clearAll()
UserDefaults.standard.removeObject(forKey: "auto_login_enabled")
```

## 🐛 Troubleshooting

### Common Issues

**Issue: "User not found" when signing in**
- Username is case-sensitive
- Check spelling
- User may not have created account yet

**Issue: Apple Sign In doesn't work**
- Ensure capability is enabled in Xcode
- Check bundle ID is correct
- Verify device is signed into iCloud

**Issue: Google Sign In button does nothing**
- Follow `GOOGLE_SIGNIN_SETUP.md` completely
- Check client ID in Info.plist
- Verify URL scheme is configured

**Issue: Auto-login not working**
- Check toggle is enabled in profile
- Verify credentials saved in Keychain
- Check for keychain access errors

**Issue: Password validation fails**
- Ensure at least 8 characters
- Include both letters and numbers
- Check for special characters if required

### Debug Mode

Enable authentication logging:
```swift
// In AuthenticationManager
print("🔐 Auth state: \(authState)")
print("👤 Current user: \(currentUser?.displayName ?? "none")")
```

## 📊 Analytics & Monitoring

Track authentication events:
```swift
// After successful sign in
print("✅ User signed in: \(user.displayName)")
print("   Method: \(user.authMethod.rawValue)")
print("   Time: \(user.lastLoginAt)")

// Track errors
print("❌ Auth error: \(error.localizedDescription)")
```

## 🔄 Migration from Mock Auth

The authentication system has completely replaced mock user IDs:

**Before:**
```swift
let mockUserID = "mock_user_\(UUID().uuidString)"
```

**After:**
```swift
let userId = try await AuthenticationManager.shared.getCurrentUserID()
```

All services automatically use real authenticated user IDs.

## 🎯 Best Practices

1. **Always check authentication state**
   ```swift
   guard authManager.isAuthenticated else { return }
   ```

2. **Handle errors gracefully**
   ```swift
   do {
       try await authManager.signIn(...)
   } catch {
       // Show user-friendly error message
   }
   ```

3. **Secure password requirements**
   - Enforce minimum length
   - Require alphanumeric
   - Consider special characters

4. **Respect user privacy**
   - Email is optional
   - Clear data on account deletion
   - Secure token storage

5. **Test all auth flows**
   - Sign up
   - Sign in
   - Auto-login
   - Sign out
   - Account deletion

## 📚 API Reference

### AuthenticationManager

**Properties:**
- `currentUser: AuthenticatedUser?` - Currently authenticated user
- `isAuthenticated: Bool` - Authentication state
- `isAutoLoginEnabled: Bool` - Auto-login preference

**Methods:**
- `signUp(username:email:password:displayName:)` - Create new account
- `signIn(username:password:)` - Sign in with credentials
- `signInWithApple()` - Sign in with Apple ID
- `signInWithGoogle()` - Sign in with Google
- `signOut()` - Sign out current user
- `deleteAccount()` - Delete user account
- `setAutoLogin(enabled:)` - Enable/disable auto-login
- `getCurrentUserID()` - Get current user ID for CloudKit

### AuthenticatedUser

**Properties:**
- `id: String` - Unique user identifier
- `email: String?` - User email (optional)
- `displayName: String` - Display name
- `authMethod: AuthenticationMethod` - How user signed in
- `createdAt: Date` - Account creation date
- `lastLoginAt: Date` - Last login timestamp

## 🚀 Future Enhancements

Potential additions:
- [ ] Biometric authentication (Face ID / Touch ID)
- [ ] Two-factor authentication
- [ ] Password reset via email
- [ ] Social media integration (Facebook, Twitter)
- [ ] Anonymous sign-in option
- [ ] Account linking (link multiple auth methods)

## 📞 Support

For issues or questions:
1. Check this README (AUTH_README.md)
2. Review `GOOGLE_SIGNIN_SETUP.md` for Google Sign In
3. Check `Backend/BACKEND_README.md` for CloudKit integration
4. Review error messages and logs

---

**Last Updated:** November 15, 2025
**Status:** ✅ Fully Implemented
**Version:** 1.0.0
