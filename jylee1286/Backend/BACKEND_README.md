# ZenFocus CloudKit Backend

## 📋 Overview

This directory contains the complete CloudKit backend infrastructure for the ZenFocus iOS app, including data models, services, and CI/CD configuration.

**⚠️ Important: Authentication is NOT yet implemented.** All code uses placeholder/mock user IDs. See the [Authentication Roadmap](#authentication-roadmap) section for implementation guidance.

## 🗂 Directory Structure

```
Backend/
├── README.md                           # This file
├── CLOUDKIT_SETUP.md                   # CloudKit configuration guide
├── XCODE_CLOUD_SETUP.md                # CI/CD setup guide
│
├── Models/
│   └── CloudKitModels.swift            # Data models (User, Challenge, Transaction, ScreenTime)
│
├── Services/
│   ├── CloudKitManager.swift           # Core CloudKit manager (singleton)
│   ├── UserService.swift               # User CRUD operations
│   ├── ChallengeService.swift          # Challenge CRUD operations
│   ├── TransactionService.swift        # Transaction CRUD operations
│   ├── ScreenTimeService.swift         # Screen time CRUD operations
│   └── AuthenticationService.swift     # Authentication placeholder (TODO)
│
├── ViewModels/
│   └── CloudKitViewModel.swift         # SwiftUI ViewModel example
│
└── Examples/
    └── CloudKitExampleView.swift       # SwiftUI integration example
```

## 🚀 Quick Start

### 1. Enable CloudKit
Follow instructions in [`CLOUDKIT_SETUP.md`](./CLOUDKIT_SETUP.md):
- Enable iCloud capability
- Add CloudKit container
- Configure Info.plist
- Set up CloudKit Dashboard

### 2. Create Record Types
In CloudKit Dashboard, create these record types:
- **User** - User profiles and data
- **Challenge** - User challenges
- **Transaction** - Coin transactions
- **ScreenTime** - App usage tracking

### 3. Use Services in Your App

```swift
import SwiftUI

@MainActor
class MyViewModel: ObservableObject {
    private let userService = UserService()

    func loadUser() async {
        do {
            // Creates or fetches user (using mock ID for now)
            let user = try await userService.fetchCurrentUser()
            print("User: \(user.displayName)")
        } catch {
            print("Error: \(error)")
        }
    }
}
```

### 4. View Example Integration
Check out `Examples/CloudKitExampleView.swift` for a complete working example.

## 📦 Available Services

### CloudKitManager
Core singleton managing CloudKit operations:
- Container initialization
- iCloud status checking
- Generic CRUD operations
- Batch operations
- Error handling

### UserService
Manages user records:
- Create/update/delete users
- Manage coins and streaks
- Upload/download garden data
- Friend management
- Outfit customization

### ChallengeService
Manages challenges:
- Create challenges
- Fetch challenges (active, completed, by user)
- Complete/fail challenges
- Award rewards

### TransactionService
Tracks coin transactions:
- Record earnings/spending
- Fetch transaction history
- Calculate statistics
- Filter by type and date range

### ScreenTimeService
Manages app usage:
- Set/update screen time limits
- Track time used
- Fetch usage history
- Calculate statistics

## 🔐 Authentication Status

### Current State
- **NOT IMPLEMENTED** - Using mock user IDs
- All services work with placeholder authentication
- Code architecture ready for authentication integration

### Mock User IDs
Currently, user IDs are generated as:
```swift
"mock_user_\(UUID().uuidString)"
```

### Where Authentication is Needed
Files with `TODO` comments for authentication:
- `CloudKitManager.swift:40` - getCurrentUserID()
- `AuthenticationService.swift` - Entire file
- `UserService.swift` - All user creation/fetching methods
- `ChallengeService.swift` - Authorization checks
- `TransactionService.swift` - User scoping
- `ScreenTimeService.swift` - User scoping

## 🛠 Authentication Roadmap

### Step 1: Enable Sign in with Apple
1. Add **Sign in with Apple** capability in Xcode
2. Configure App ID in Apple Developer Portal
3. Set up service IDs if needed

### Step 2: Implement AuthenticationService
In `AuthenticationService.swift`:
```swift
// Uncomment imports
import AuthenticationServices
import CryptoKit

// Implement ASAuthorizationControllerDelegate
// Add real sign-in logic
// Store credentials in Keychain
```

### Step 3: Update Services
Replace mock user IDs:
```swift
// OLD (current):
let userID = try await cloudKit.getCurrentUserID()

// NEW (after auth):
let userID = try await AuthenticationService.shared.getUserID()
```

### Step 4: Add Authorization Checks
Example for ChallengeService:
```swift
func completeChallenge(recordID: CKRecord.ID) async throws -> ZFChallenge {
    // Get authenticated user
    let userID = try await AuthenticationService.shared.getUserID()

    // Verify challenge belongs to user
    let challenge = try await fetchChallenge(recordID: recordID)
    guard challenge.assignedTo.recordID.recordName == userID else {
        throw ChallengeServiceError.notAuthorized
    }

    // Continue...
}
```

### Step 5: Update CloudKit Security
In CloudKit Dashboard:
- Update security roles
- Set proper read/write permissions
- Configure private vs public database access

### Step 6: Test
- Test sign in flow
- Verify data scoping
- Test authorization checks
- Validate security rules

## 💻 SwiftUI Integration

### Using CloudKitViewModel

```swift
import SwiftUI

struct MyView: View {
    @StateObject private var viewModel = CloudKitViewModel()

    var body: some View {
        VStack {
            if let user = viewModel.currentUser {
                Text("Hello, \(user.displayName)!")
                Text("Coins: \(user.coins)")
            }

            if viewModel.isLoading {
                ProgressView()
            }
        }
        .task {
            await viewModel.loadUserData()
        }
    }
}
```

### Adding Custom Operations

```swift
extension CloudKitViewModel {
    func customOperation() async {
        isLoading = true

        do {
            // Your custom CloudKit operation
            let result = try await userService.someMethod()
            // Update UI
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
```

## 🔄 CI/CD with Xcode Cloud

### Setup
Follow [`XCODE_CLOUD_SETUP.md`](./XCODE_CLOUD_SETUP.md) for complete setup.

### Build Scripts
Located in `ci_scripts/`:
- `ci_post_clone.sh` - Post-clone setup
- `ci_pre_xcodebuild.sh` - Pre-build tasks
- `ci_post_xcodebuild.sh` - Post-build tasks

### Environment Variables
Set in App Store Connect:
- `CLOUDKIT_CONTAINER_ID`
- `CLOUDKIT_ENVIRONMENT`
- `ENABLE_AUTHENTICATION` (for future use)

## 🧪 Testing

### Unit Tests Example
```swift
import XCTest
@testable import Startup

class UserServiceTests: XCTestCase {
    let userService = UserService()

    func testCreateUser() async throws {
        let user = try await userService.createUser(
            displayName: "Test User",
            coins: 100
        )

        XCTAssertEqual(user.displayName, "Test User")
        XCTAssertEqual(user.coins, 100)
    }
}
```

### Integration Tests
Test complete workflows:
```swift
func testChallengeCompletion() async throws {
    // Create user
    let user = try await userService.createUser(displayName: "Test")

    // Create challenge
    let challenge = try await challengeService.createChallenge(...)

    // Complete challenge
    let completed = try await challengeService.completeChallenge(
        recordID: challenge.recordID,
        userID: user.userIdentifier
    )

    // Verify rewards
    let updatedUser = try await userService.fetchUser(byIdentifier: user.userIdentifier)
    XCTAssertEqual(updatedUser.coins, user.coins + challenge.reward)
}
```

## 📊 Data Models

### User
- Profile information
- Coins and streak
- Friend references
- Garden data (CKAsset)
- Outfit customization (JSON)

### Challenge
- Title and description
- Reward amount
- Assigned to user
- Created by user
- Status (pending/completed/failed)
- Challenge type and target

### Transaction
- User reference
- Type (earn/spend)
- Item name
- Amount
- Metadata (JSON)

### ScreenTime
- User reference
- App name
- Time limit
- Time used
- Date

## 🔒 Security Best Practices

### Current State (Before Auth)
- All data in private database
- Mock user IDs (development only)
- No real user isolation

### After Authentication
- Implement proper user scoping
- Add authorization checks
- Use CloudKit security roles
- Validate all user actions
- Encrypt sensitive data

### Never Commit
- API keys
- Secrets
- Real user data
- CloudKit credentials

## 🐛 Troubleshooting

### Common Issues

**CloudKit container not found:**
- Check container identifier spelling
- Verify capability is enabled
- Restart Xcode

**Permission denied:**
- Check iCloud account on device
- Verify CloudKit permissions
- Check security roles in Dashboard

**Data not syncing:**
- Check network connection
- Verify iCloud status
- Check CloudKit logs

**Build fails in Xcode Cloud:**
- Review build logs
- Check environment variables
- Verify signing certificates

### Debug Mode
Enable CloudKit logging:
```swift
// In scheme environment variables:
CK_LOGGING_LEVEL = 1
```

## 📚 Resources

- [CloudKit Documentation](https://developer.apple.com/documentation/cloudkit)
- [Xcode Cloud Documentation](https://developer.apple.com/xcode-cloud)
- [Sign in with Apple](https://developer.apple.com/sign-in-with-apple)
- [App Store Connect](https://appstoreconnect.apple.com)

## 🎯 Next Steps

1. **Complete CloudKit Setup**
   - Follow `CLOUDKIT_SETUP.md`
   - Create record types
   - Test basic operations

2. **Integrate with App**
   - Use services in your views
   - Connect to dashboard
   - Test data flow

3. **Set Up CI/CD**
   - Follow `XCODE_CLOUD_SETUP.md`
   - Configure workflows
   - Test builds

4. **Implement Authentication**
   - Add Sign in with Apple
   - Replace mock user IDs
   - Update security rules
   - Test authorization

5. **Production Deployment**
   - Deploy CloudKit schema
   - Configure TestFlight
   - Submit to App Store

## 💡 Tips

- Start with CloudKit Development environment
- Test thoroughly before deploying to Production
- Monitor CloudKit quota usage
- Use batch operations for better performance
- Implement proper error handling
- Add offline support for better UX
- Cache frequently accessed data

## 🤝 Contributing

When adding new features:
1. Follow existing code patterns
2. Add comprehensive error handling
3. Update documentation
4. Add tests
5. Update this README
6. Mark authentication TODOs clearly

---

**Last Updated:** November 15, 2025
**Status:** ✅ CloudKit foundation complete | ⚠️ Authentication pending
**Version:** 1.0.0
