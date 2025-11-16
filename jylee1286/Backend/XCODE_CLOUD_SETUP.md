# Xcode Cloud CI/CD Setup for ZenFocus

## Overview
This guide walks you through setting up Xcode Cloud for continuous integration and deployment of your CloudKit-powered ZenFocus app.

## Prerequisites
- Active Apple Developer Program membership ($99/year)
- Repository on GitHub, GitLab, Bitbucket, or self-hosted Git
- Xcode 13 or later
- macOS 12.0 (Monterey) or later

## Step 1: Connect Your Repository

### 1.1 Open Xcode Cloud
1. Open your project in Xcode
2. Go to **Product** → **Xcode Cloud** → **Create Workflow**
3. If prompted, sign in with your Apple ID (Developer Program member)

### 1.2 Connect Source Control
1. Select your Git provider (GitHub, GitLab, Bitbucket, etc.)
2. Authorize Xcode to access your repository
3. Select the repository containing your ZenFocus project
4. Grant necessary permissions for Xcode Cloud to:
   - Read repository contents
   - Create webhooks
   - Report build status

## Step 2: Create Workflows

### 2.1 Default Workflow
Xcode Cloud will suggest a default workflow. Customize it based on your needs:

**Development Workflow:**
- **Name**: Development Build
- **Branch**: `develop` or `main`
- **Trigger**: On every commit
- **Actions**:
  - Build
  - Test (iOS Simulator)
  - Archive
- **Post-Actions**:
  - Internal TestFlight (optional)

**Production Workflow:**
- **Name**: Production Release
- **Branch**: `release/*` or tags matching `v*`
- **Trigger**: On tag creation
- **Actions**:
  - Build
  - Test
  - Archive
  - Submit to App Store Connect
- **Post-Actions**:
  - External TestFlight
  - App Store submission

### 2.2 Workflow Configuration File
Workflows are stored in: `.xcode-cloud/*.yml`

Example workflow (automatically created by Xcode):
```yaml
version: 1
workflows:
  development:
    name: Development Build
    branch_patterns:
      - develop
      - main
    actions:
      - name: Build & Test
        platform: iOS
        scheme: Startup
        destination: 'platform=iOS Simulator,name=iPhone 14'
        test: true
        archive: true
```

## Step 3: Configure Environment Variables

### 3.1 Set Environment Variables in Xcode Cloud
1. Go to **App Store Connect**
2. Navigate to **Xcode Cloud** → **Settings**
3. Select your app
4. Go to **Environment** tab
5. Add the following variables:

| Variable Name | Value | Description |
|--------------|-------|-------------|
| `CLOUDKIT_CONTAINER_ID` | `iCloud.com.yourcompany.ZenFocus` | Your CloudKit container identifier |
| `CLOUDKIT_ENVIRONMENT` | `Development` or `Production` | CloudKit environment |
| `ENABLE_AUTHENTICATION` | `false` | Set to `true` when auth is implemented |

### 3.2 Secret Environment Variables
For sensitive data (API keys, tokens):
1. Mark variables as **Secret**
2. These won't be visible in logs
3. Access via `$VARIABLE_NAME` in scripts

## Step 4: Configure Build Scripts

Build scripts are located in `ci_scripts/`:

### 4.1 Make Scripts Executable
```bash
chmod +x ci_scripts/*.sh
```

### 4.2 Script Execution Order
1. **ci_post_clone.sh** - Runs after repository clone
   - Install dependencies
   - Set up environment
   - Configure build settings

2. **ci_pre_xcodebuild.sh** - Runs before build starts
   - Run linters
   - Generate code
   - Verify configuration

3. **ci_post_xcodebuild.sh** - Runs after build succeeds
   - Generate reports
   - Upload artifacts
   - Send notifications

### 4.3 Available Environment Variables
Xcode Cloud provides these variables:

| Variable | Description |
|----------|-------------|
| `CI_WORKSPACE` | Path to workspace directory |
| `CI_WORKFLOW` | Workflow name |
| `CI_BRANCH` | Current branch |
| `CI_TAG` | Tag name (if triggered by tag) |
| `CI_BUILD_NUMBER` | Unique build number |
| `CI_COMMIT` | Commit SHA |
| `CI_XCODE_VERSION` | Xcode version |

## Step 5: Configure Build Settings

### 5.1 Signing & Capabilities
1. Ensure **Automatically manage signing** is enabled
2. Or configure manual signing with proper provisioning profiles
3. Upload certificates to App Store Connect

### 5.2 CloudKit Entitlements
Verify in your `.entitlements` file:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.icloud-container-identifiers</key>
    <array>
        <string>iCloud.com.yourcompany.ZenFocus</string>
    </array>
    <key>com.apple.developer.icloud-services</key>
    <array>
        <string>CloudKit</string>
    </array>
</dict>
</plist>
```

## Step 6: Testing Strategy

### 6.1 Unit Tests
Create tests for CloudKit services:
```swift
import XCTest
@testable import Startup

class CloudKitTests: XCTestCase {
    func testUserCreation() async throws {
        let userService = UserService()
        let user = try await userService.createUser(displayName: "Test User")
        XCTAssertNotNil(user)
    }
}
```

### 6.2 UI Tests (Optional)
Test CloudKit integration in UI:
```swift
func testDashboardLoadsUserData() throws {
    let app = XCUIApplication()
    app.launch()
    // Add assertions
}
```

### 6.3 Configure Test Plans
1. Create test plan: **Product** → **Test Plan** → **New Test Plan**
2. Configure for different environments
3. Include in Xcode Cloud workflow

## Step 7: Deployment Configuration

### 7.1 TestFlight Distribution
1. In Xcode Cloud workflow, enable **TestFlight Internal Testing**
2. Add internal testers in App Store Connect
3. Optionally enable external testing

### 7.2 App Store Submission
1. Configure **Submit for Review** post-action
2. Set up App Store metadata in App Store Connect
3. Define submission workflow trigger (e.g., version tags)

### 7.3 Version Management
Automatically increment build numbers:
```bash
# In ci_post_clone.sh
agvtool next-version -all
```

## Step 8: Monitoring & Notifications

### 8.1 Build Notifications
Configure in App Store Connect:
1. Go to **Users and Access** → **Notifications**
2. Enable:
   - Build succeeded
   - Build failed
   - TestFlight ready
3. Add email addresses or Slack webhook

### 8.2 View Build Logs
1. Go to **App Store Connect** → **Xcode Cloud**
2. Select your app
3. View recent builds and logs

### 8.3 Build Analytics
Monitor:
- Build success rate
- Average build time
- Test pass rate
- Distribution metrics

## Step 9: Best Practices

### 9.1 Branch Strategy
- `main` - Production-ready code
- `develop` - Development branch
- `feature/*` - Feature branches
- `release/*` - Release candidates

### 9.2 Workflow Triggers
- **Push to develop**: Run tests, build for internal testing
- **Pull Request**: Run tests only
- **Tag `v*`**: Full build, test, and App Store submission

### 9.3 CloudKit Considerations
- Use **Development** environment for CI/CD testing
- Deploy to **Production** only for App Store releases
- Test schema changes before deploying to production
- Monitor CloudKit quota usage

### 9.4 Security
- Never commit API keys or secrets
- Use Xcode Cloud environment variables for sensitive data
- Rotate secrets regularly
- Review access permissions periodically

## Step 10: Troubleshooting

### Common Issues

**Build Fails with CloudKit Errors:**
- Verify iCloud capability is enabled
- Check container identifier spelling
- Ensure provisioning profile includes CloudKit

**Authentication Errors (Future):**
- Verify Sign in with Apple capability
- Check bundle ID configuration
- Validate service IDs in Developer Portal

**Script Execution Fails:**
- Ensure scripts are executable (`chmod +x`)
- Check script syntax
- Review environment variables

**Signing Issues:**
- Regenerate certificates in Developer Portal
- Update provisioning profiles
- Enable automatic signing

### Debug Tips
1. Add verbose logging to scripts:
   ```bash
   set -x # Print commands as they execute
   ```

2. Check Xcode Cloud logs in App Store Connect

3. Test scripts locally:
   ```bash
   ./ci_scripts/ci_post_clone.sh
   ```

## Resources

- [Xcode Cloud Documentation](https://developer.apple.com/documentation/xcode/xcode-cloud)
- [CloudKit Documentation](https://developer.apple.com/documentation/cloudkit)
- [App Store Connect](https://appstoreconnect.apple.com/)
- [WWDC Sessions on Xcode Cloud](https://developer.apple.com/videos/xcode-cloud)

## Next Steps

When implementing authentication:
1. Update environment variables
2. Add authentication tests
3. Update build scripts to handle auth tokens
4. Configure Sign in with Apple in workflows
5. Test authentication flow in CI/CD pipeline

---

For questions or issues, refer to the main CloudKit setup documentation or Apple Developer Support.
