# Google Sign In Setup Guide

## Overview
This guide will walk you through setting up Google Sign In for your ZenFocus app.

## Prerequisites
- Google Cloud Console account
- Xcode project with Bundle ID configured
- iOS 13.0 or later

## Step 1: Create Google Cloud Project

### 1.1 Go to Google Cloud Console
1. Visit [Google Cloud Console](https://console.cloud.google.com/)
2. Sign in with your Google account
3. Click "Create Project" or select existing project

### 1.2 Create New Project
- Project Name: `ZenFocus`
- Organization: Your organization (or leave default)
- Click "Create"

## Step 2: Enable Google Sign In API

### 2.1 Navigate to APIs & Services
1. In Google Cloud Console, go to **APIs & Services** → **Library**
2. Search for "Google Sign-In"
3. Click "Google Sign-In API"
4. Click "Enable"

## Step 3: Create OAuth 2.0 Client ID

### 3.1 Configure OAuth Consent Screen
1. Go to **APIs & Services** → **OAuth consent screen**
2. Select **External** (or Internal if G Suite)
3. Fill in required fields:
   - App name: `ZenFocus`
   - User support email: Your email
   - Developer contact: Your email
4. Click "Save and Continue"
5. Add scopes (optional for basic sign-in)
6. Click "Save and Continue"

### 3.2 Create iOS Client ID
1. Go to **APIs & Services** → **Credentials**
2. Click **Create Credentials** → **OAuth client ID**
3. Select **iOS** as application type
4. Fill in details:
   - Name: `ZenFocus iOS`
   - Bundle ID: `com.yourcompany.ZenFocus` (must match Xcode)
5. Click "Create"
6. **Save the Client ID** - you'll need this

## Step 4: Add Google Sign In SDK to Xcode

### 4.1 Add Swift Package Dependency
1. Open your Xcode project
2. Go to **File** → **Add Package Dependencies**
3. Enter URL: `https://github.com/google/GoogleSignIn-iOS`
4. Select version: **7.0.0** or later
5. Click "Add Package"
6. Select **GoogleSignIn** and **GoogleSignInSwift**
7. Click "Add Package"

### 4.2 Alternative: CocoaPods
If using CocoaPods, add to `Podfile`:
```ruby
pod 'GoogleSignIn', '~> 7.0'
```

Then run:
```bash
pod install
```

## Step 5: Configure Xcode Project

### 5.1 Add URL Scheme
1. Open your project settings in Xcode
2. Select your app target
3. Go to **Info** tab
4. Expand **URL Types**
5. Click **+** to add new URL type
6. Set **URL Schemes** to your reversed client ID:
   - Format: `com.googleusercontent.apps.YOUR_CLIENT_ID`
   - Example: `com.googleusercontent.apps.123456789-abcdefg.apps.googleusercontent.com`

### 5.2 Update Info.plist
Add the following to your `Info.plist`:

```xml
<key>GIDClientID</key>
<string>YOUR_CLIENT_ID.apps.googleusercontent.com</string>

<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.googleusercontent.apps.YOUR_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

Replace `YOUR_CLIENT_ID` with your actual Client ID from Google Cloud Console.

## Step 6: Implement Google Sign In

### 6.1 Update AuthenticationManager.swift

Replace the placeholder Google Sign In method with:

```swift
import GoogleSignIn

func signInWithGoogle() async throws {
    authState = .authenticating

    guard let windowScene = await UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let rootViewController = await windowScene.windows.first?.rootViewController else {
        throw AuthenticationError.googleSignInFailed(
            NSError(domain: "No root view controller", code: -1)
        )
    }

    do {
        let result = try await GIDSignIn.sharedInstance.signIn(
            withPresenting: rootViewController
        )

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

        // Save Google tokens for session restoration
        if let idToken = user.idToken?.tokenString {
            try keychain.save(idToken, forKey: "google_id_token")
        }

        _ = try await userService.createUser(displayName: displayName, coins: 0, streak: 0)

        currentUser = authenticatedUser
        authState = .authenticated(authenticatedUser)

        print("✅ Google Sign In successful: \(displayName)")
    } catch {
        authState = .unauthenticated
        throw AuthenticationError.googleSignInFailed(error)
    }
}
```

### 6.2 Add Sign Out Support

Update the sign out method:

```swift
case .google:
    GIDSignIn.sharedInstance.signOut()
    try? keychain.delete(key: "google_id_token")
```

### 6.3 Add Session Restoration

In `attemptAutoLogin()` for Google:

```swift
case .google:
    // Attempt to restore previous sign-in
    GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
        if let user = user, error == nil {
            // User is signed in
            if let user = try? self.keychain.load(
                key: KeychainHelper.Keys.currentUser,
                as: AuthenticatedUser.self
            ) {
                Task { @MainActor in
                    self.currentUser = user
                    self.authState = .authenticated(user)
                    print("✅ Auto-login successful (Google)")
                }
            }
        } else {
            // Need to sign in again
            Task { @MainActor in
                try? await self.signOut()
            }
        }
    }
```

## Step 7: Update App Delegate (if needed)

If using SceneDelegate, add to `SceneDelegate.swift`:

```swift
func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let url = URLContexts.first?.url else { return }

    GIDSignIn.sharedInstance.handle(url)
}
```

Or in SwiftUI App, add to `StartupApp.swift`:

```swift
import GoogleSignIn

@main
struct StartupApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
```

## Step 8: Test Google Sign In

### 8.1 Run on Device or Simulator
1. Build and run your app
2. Tap "Sign in with Google"
3. Follow the Google authentication flow
4. Verify successful sign-in

### 8.2 Test Auto-Login
1. Enable "Remember me" when signing in
2. Close the app
3. Reopen - should auto-login
4. Verify session is restored

## Troubleshooting

### Common Issues

**Error: "Invalid Client ID"**
- Verify Client ID in Info.plist matches Google Cloud Console
- Check Bundle ID matches in both Xcode and Google Console

**Error: "URL scheme not found"**
- Verify reversed client ID in URL Types
- Format: `com.googleusercontent.apps.YOUR_CLIENT_ID`

**Error: "No presenting view controller"**
- Ensure window scene is properly set up
- Check root view controller is available

**Sign-in popup doesn't appear**
- Check internet connection
- Verify Google Sign In API is enabled in Console
- Check app permissions

### Debug Tips

1. Enable verbose logging:
```swift
GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: "YOUR_CLIENT_ID")
// Add logging
```

2. Check Console.app for Google Sign In errors

3. Verify OAuth consent screen is configured

## Security Best Practices

1. **Never commit Client ID secrets**
   - Add to `.gitignore`: `GoogleService-Info.plist`
   - Use environment variables for sensitive data

2. **Validate tokens server-side**
   - Verify ID tokens on your backend
   - Don't trust client-only validation

3. **Use HTTPS only**
   - All API calls should use HTTPS
   - No HTTP fallbacks

4. **Rotate credentials regularly**
   - Update Client ID periodically
   - Revoke old credentials in Google Console

## Additional Resources

- [Google Sign-In for iOS Documentation](https://developers.google.com/identity/sign-in/ios)
- [GoogleSignIn-iOS GitHub](https://github.com/google/GoogleSignIn-iOS)
- [Google Cloud Console](https://console.cloud.google.com/)

## Support

For Google Sign-In specific issues:
- [Stack Overflow](https://stackoverflow.com/questions/tagged/google-signin)
- [Google Issue Tracker](https://issuetracker.google.com/issues?q=componentid:190819)

---

**Last Updated:** November 15, 2025
**Google Sign In SDK Version:** 7.0.0+
