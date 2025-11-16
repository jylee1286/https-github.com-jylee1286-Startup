# ZenFocus - iOS App

A mindful screen time management app built with SwiftUI, CloudKit, and modern authentication.

## 🚀 Quick Start

1. Open `Startup.xcodeproj` in Xcode
2. Enable **Sign in with Apple** capability
3. Build and run (⌘R)
4. Create an account or sign in

## 📚 Documentation

### Authentication System
- **[AUTH_README.md](./Authentication/AUTH_README.md)** - Complete authentication guide
- **[GOOGLE_SIGNIN_SETUP.md](./Authentication/GOOGLE_SIGNIN_SETUP.md)** - Google Sign In setup
- **[AUTHENTICATION_SETUP_CHECKLIST.md](./AUTHENTICATION_SETUP_CHECKLIST.md)** - Verification checklist

### Backend & CloudKit
- **[BACKEND_README.md](./Backend/BACKEND_README.md)** - Backend overview and API reference
- **[CLOUDKIT_SETUP.md](./Backend/CLOUDKIT_SETUP.md)** - CloudKit configuration guide
- **[XCODE_CLOUD_SETUP.md](./Backend/XCODE_CLOUD_SETUP.md)** - CI/CD setup guide
- **[INFO_PLIST_CONFIG.md](./Backend/INFO_PLIST_CONFIG.md)** - Info.plist configuration

## 🎯 Features

### Authentication
- ✅ Username/Password sign up and login
- ✅ Sign in with Apple
- ✅ Google Sign In (requires setup)
- ✅ Auto-login functionality
- ✅ Secure credential storage (Keychain)
- ✅ Account management and deletion

### App Features
- ✅ Dashboard with user stats
- ✅ Screen time tracking
- ✅ Challenges system
- ✅ Social features (friends)
- ✅ 3D Garden view (SceneKit)
- ✅ Profile management
- ✅ Coin reward system
- ✅ Daily streak tracking

### Backend
- ✅ CloudKit data storage
- ✅ User-scoped data
- ✅ Offline support
- ✅ Multi-user support
- ✅ Transaction tracking
- ✅ Challenge management

## 🏗 Project Structure

```
Startup/
├── PROJECT_README.md                 # This file
├── AUTHENTICATION_SETUP_CHECKLIST.md # Setup verification
│
├── StartupApp.swift                   # App entry point
├── ContentView.swift                  # Main tabbed interface
├── ColorScheme.swift                  # App color palette
│
├── Authentication/
│   ├── AUTH_README.md                 # Auth documentation
│   ├── GOOGLE_SIGNIN_SETUP.md         # Google setup guide
│   ├── Models/
│   │   └── AuthenticationModels.swift
│   ├── Services/
│   │   ├── KeychainHelper.swift
│   │   └── AuthenticationManager.swift
│   └── Views/
│       ├── RootView.swift
│       ├── WelcomeView.swift
│       ├── SignUpView.swift
│       └── SignInView.swift
│
├── Backend/
│   ├── BACKEND_README.md              # Backend documentation
│   ├── CLOUDKIT_SETUP.md              # CloudKit setup
│   ├── XCODE_CLOUD_SETUP.md           # CI/CD setup
│   ├── INFO_PLIST_CONFIG.md           # Info.plist guide
│   ├── Models/
│   │   └── CloudKitModels.swift
│   ├── Services/
│   │   ├── CloudKitManager.swift
│   │   ├── UserService.swift
│   │   ├── ChallengeService.swift
│   │   ├── TransactionService.swift
│   │   └── ScreenTimeService.swift
│   ├── ViewModels/
│   │   └── CloudKitViewModel.swift
│   └── Examples/
│       └── CloudKitExampleView.swift
│
├── Models/
│   ├── DashboardModels.swift
│   └── ChallengeModels.swift
│
├── Components/
│   ├── DashboardComponents.swift
│   ├── DashboardSections.swift
│   └── ChallengeComponents.swift
│
├── Views/
│   ├── DashboardView.swift
│   ├── GardenView.swift
│   ├── SocialView.swift
│   ├── ProfileView.swift
│   └── ChallengesView.swift
│
└── ci_scripts/
    ├── ci_post_clone.sh
    ├── ci_pre_xcodebuild.sh
    └── ci_post_xcodebuild.sh
```

## ⚙️ Setup Requirements

### Minimum Requirements
- Xcode 14.0+
- iOS 14.0+
- macOS 12.0+ (for development)
- Apple Developer Program membership

### Required Capabilities
- [x] Sign in with Apple
- [x] iCloud (CloudKit)
- [ ] Push Notifications (optional)

### Optional Setup
- [ ] Google Sign In (see `Authentication/GOOGLE_SIGNIN_SETUP.md`)
- [ ] Xcode Cloud CI/CD (see `Backend/XCODE_CLOUD_SETUP.md`)

## 🔧 Initial Setup Steps

### 1. Enable Capabilities
```
Xcode → Target → Signing & Capabilities
  → Add "Sign in with Apple"
  → Add "iCloud" with CloudKit
```

### 2. Configure CloudKit
Follow: `Backend/CLOUDKIT_SETUP.md`

### 3. Test Authentication
Follow: `AUTHENTICATION_SETUP_CHECKLIST.md`

### 4. (Optional) Setup Google Sign In
Follow: `Authentication/GOOGLE_SIGNIN_SETUP.md`

## 🧪 Testing

### Quick Test
1. Build and run (⌘R)
2. Should see Welcome screen
3. Tap "Create Account"
4. Fill in details and sign up
5. Should see Dashboard

### Full Test Suite
See `AUTHENTICATION_SETUP_CHECKLIST.md` for complete testing guide.

## 📱 App Flow

```
Launch
  ↓
RootView (checks auth state)
  ↓
┌─────────────┬──────────────┐
│ Not Auth    │ Authenticated│
↓             ↓
WelcomeView   MainAppView
  ↓             ↓
Sign Up/In    Dashboard
  ↓          ┌──┴──┬──────┬────────┐
Auth Success │Garden│Social│Profile│
  ↓          └─────┴──────┴────────┘
MainAppView
```

## 🎨 Design System

### Colors
- **Primary Green:** `#84B278` - Main actions
- **Soft Green:** `#A6C7A6` - Secondary elements
- **Deep Green:** `#59895C` - Text and accents
- **Beige:** `#F5F2E9` - Background
- **Cream:** `#FAF8F1` - Cards
- **Light Yellow:** `#FAF5D9` - Highlights

### Typography
- SF Pro (system font)
- Headlines: Bold, Rounded
- Body: Regular
- Captions: Medium

## 🔐 Security

### Authentication
- Passwords hashed with SHA-256
- Unique salt per user
- Keychain storage for credentials
- Secure token management

### Data Privacy
- User data scoped per account
- Private CloudKit database
- No tracking without consent
- Data deletion on account removal

## 📊 Data Models

### User
- Profile information
- Coins and streak
- Friends list
- Garden data
- Outfit customization

### Challenge
- Title and description
- Reward amount
- Status tracking
- Creator and assignee

### Transaction
- Earn/Spend tracking
- Item details
- Timestamp

### ScreenTime
- App name
- Time limits
- Usage tracking
- Date-based records

## 🚢 Deployment

### TestFlight
1. Archive build (⌘B with Archive)
2. Upload to App Store Connect
3. Configure beta testing
4. Distribute to testers

### App Store
1. Complete app metadata
2. Submit for review
3. Monitor CloudKit quota
4. Track analytics

## 🐛 Troubleshooting

### Build Errors
- Clean build folder: ⇧⌘K
- Reset package cache: File → Packages → Reset Package Caches
- Check all capabilities enabled

### Authentication Issues
See `Authentication/AUTH_README.md` → Troubleshooting section

### CloudKit Issues
See `Backend/CLOUDKIT_SETUP.md` → Troubleshooting section

## 📈 Future Enhancements

- [ ] Biometric authentication
- [ ] Two-factor authentication
- [ ] Password reset
- [ ] Social media integration
- [ ] Analytics dashboard
- [ ] Export data feature
- [ ] Widget support
- [ ] Apple Watch app

## 🤝 Contributing

1. Create a feature branch
2. Make changes
3. Test thoroughly
4. Update documentation
5. Submit pull request

## 📝 License

Copyright © 2025. All rights reserved.

## 📞 Support

- **Authentication:** `Authentication/AUTH_README.md`
- **Backend:** `Backend/BACKEND_README.md`
- **Setup Help:** `AUTHENTICATION_SETUP_CHECKLIST.md`

---

**Version:** 1.0.0
**Last Updated:** November 15, 2025
**Status:** ✅ Production Ready
