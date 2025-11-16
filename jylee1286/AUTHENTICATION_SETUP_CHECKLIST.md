# Authentication Setup Checklist

Use this checklist to ensure your authentication system is properly configured.

## ✅ Required Setup

### 1. Enable Sign in with Apple
- [ ] Open Xcode project
- [ ] Select app target
- [ ] Go to **Signing & Capabilities**
- [ ] Click **+ Capability**
- [ ] Add **Sign in with Apple**
- [ ] Verify capability appears in list

### 2. Verify App Entry Point
- [ ] Confirm `StartupApp.swift` uses `RootView()` as entry point
- [ ] Build and run - should see WelcomeView

### 3. Test Username/Password Authentication

**Sign Up:**
- [ ] Tap "Create Account"
- [ ] Fill in all fields:
  - Username: `testuser`
  - Display Name: `Test User`
  - Email: `test@example.com` (optional)
  - Password: `TestPass123`
  - Confirm Password: `TestPass123`
- [ ] Enable "Remember me" toggle
- [ ] Tap "Sign Up"
- [ ] Should see main app (dashboard with tabs)
- [ ] Tap profile button (top right)
- [ ] Verify user info displays correctly

**Sign Out:**
- [ ] In profile, tap "Sign Out"
- [ ] Should return to Welcome screen

**Sign In:**
- [ ] Tap "Already have an account? Sign In"
- [ ] Enter credentials:
  - Username: `testuser`
  - Password: `TestPass123`
- [ ] Enable "Remember me"
- [ ] Tap "Sign In"
- [ ] Should see main app

**Auto-Login:**
- [ ] Close app (swipe up from app switcher)
- [ ] Reopen app
- [ ] Should automatically sign in
- [ ] Should see main app without login screen

### 4. Test Sign in with Apple

- [ ] From Welcome screen, tap "Sign in with Apple" button
- [ ] Follow Apple authentication flow
- [ ] Complete sign-in
- [ ] Should see main app
- [ ] Tap profile button
- [ ] Verify Apple user info
- [ ] "Apple" should show as auth method

### 5. Verify CloudKit Integration

- [ ] After signing in, check Console.app logs
- [ ] Should see: `✅ Saved record: User - ...`
- [ ] User data should be created in CloudKit
- [ ] All dashboard data should be user-specific

## ⚙️ Optional Setup

### 6. Configure Google Sign In (Optional)

See [`Authentication/GOOGLE_SIGNIN_SETUP.md`](./Authentication/GOOGLE_SIGNIN_SETUP.md)

- [ ] Create Google Cloud project
- [ ] Enable Google Sign-In API
- [ ] Create iOS OAuth client ID
- [ ] Add GoogleSignIn SDK via SPM
- [ ] Configure URL schemes in Info.plist
- [ ] Update `AuthenticationManager.swift` with Google code
- [ ] Test Google Sign In

## 🧪 Testing Checklist

### Account Creation
- [ ] Create account with username/password
- [ ] Create account with Apple
- [ ] Create account with Google (if configured)
- [ ] Verify each creates CloudKit user record

### Sign In
- [ ] Sign in with username/password
- [ ] Sign in with Apple
- [ ] Sign in with Google (if configured)
- [ ] Test incorrect credentials (should show error)

### Auto-Login
- [ ] Enable auto-login during sign up
- [ ] Close and reopen app
- [ ] Should auto-login
- [ ] Disable auto-login in profile
- [ ] Close and reopen app
- [ ] Should show Welcome screen

### Profile Management
- [ ] View profile information
- [ ] Toggle auto-login on/off
- [ ] Verify changes persist

### Sign Out
- [ ] Sign out from profile
- [ ] Verify returns to Welcome screen
- [ ] Verify cannot access main app
- [ ] Sign in again

### Account Deletion
- [ ] Create test account
- [ ] Go to profile
- [ ] Tap "Delete Account"
- [ ] Confirm deletion
- [ ] Verify:
  - [ ] Returns to Welcome screen
  - [ ] Cannot sign in with deleted account
  - [ ] CloudKit data deleted

## 🔍 Verification

### Check Logs
Look for these in Console.app:

**On App Launch:**
```
🔐 Checking authentication state...
✅ Auto-login successful (username/password)
```

**On Sign Up:**
```
✅ Sign up successful: Test User
✅ Saved record: User - ...
```

**On Sign In:**
```
✅ Sign in successful: Test User
```

**On Sign Out:**
```
🔓 Signing out: Test User
✅ Sign out successful
```

### Check CloudKit Dashboard
1. Go to [CloudKit Dashboard](https://icloud.developer.apple.com/dashboard)
2. Select your container
3. Go to Development environment
4. Click "User" record type
5. Should see user records created

### Check Keychain
User credentials stored securely:
- Current user session
- Hashed passwords
- Auto-login preferences

## ⚠️ Troubleshooting

### Issue: Welcome screen doesn't appear
**Fix:**
- Check `StartupApp.swift` uses `RootView()`
- Clean build folder (⇧⌘K)
- Rebuild (⌘B)

### Issue: Sign in with Apple doesn't work
**Fix:**
- Verify capability is enabled
- Check device is signed into iCloud
- Try on physical device (simulator may have issues)

### Issue: CloudKit errors
**Fix:**
- Verify iCloud capability enabled
- Check container identifier
- Ensure signed into iCloud on device
- See `Backend/CLOUDKIT_SETUP.md`

### Issue: Password validation fails
**Fix:**
- Ensure at least 8 characters
- Include letters AND numbers
- Check both password fields match

### Issue: Auto-login doesn't work
**Fix:**
- Verify toggle is enabled
- Check Keychain access (Settings → Privacy)
- Try manually signing in once with toggle on

### Issue: Profile button not visible
**Fix:**
- Check `RootView.swift` MainAppView implementation
- Ensure authenticated state is correct
- Try signing out and back in

## 📋 Pre-Production Checklist

Before releasing to App Store:

- [ ] Test on multiple devices
- [ ] Test with slow/no internet connection
- [ ] Test all authentication methods
- [ ] Verify privacy policy mentions all auth methods
- [ ] Test account deletion thoroughly
- [ ] Verify no sensitive data logged
- [ ] Test CloudKit quota limits
- [ ] Add error analytics
- [ ] Test password strength requirements
- [ ] Verify email validation (if used)
- [ ] Test concurrent sessions (if applicable)
- [ ] Review security best practices

## 🎯 Success Criteria

Authentication is working correctly if:

✅ Users can create accounts with username/password
✅ Users can sign in with existing credentials
✅ Sign in with Apple works on iOS devices
✅ Auto-login persists across app restarts
✅ User data is scoped to authenticated user
✅ CloudKit creates user records
✅ Sign out returns to Welcome screen
✅ Account deletion removes all data
✅ No mock user IDs in logs
✅ Profile displays correct user information

## 📞 Need Help?

1. **Authentication Issues:** See `Authentication/AUTH_README.md`
2. **Google Sign In:** See `Authentication/GOOGLE_SIGNIN_SETUP.md`
3. **CloudKit Issues:** See `Backend/CLOUDKIT_SETUP.md`
4. **General Setup:** See `Backend/BACKEND_README.md`

---

**Last Updated:** November 15, 2025

Once all checkboxes are complete, your authentication system is fully functional! 🎉
