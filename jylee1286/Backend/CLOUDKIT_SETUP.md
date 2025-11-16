# CloudKit Setup Guide for ZenFocus

## Step 1: Enable CloudKit in Xcode

### 1.1 Add iCloud Capability
1. Open your Xcode project
2. Select the **Startup** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **iCloud**
6. Check the following:
   - ☑️ CloudKit
   - ☑️ Key-value storage (optional)
7. Under "Containers" section, click **+** to add a new container
8. Create container: `iCloud.com.yourcompany.ZenFocus`
   - For development: `iCloud.com.yourcompany.ZenFocus.dev`
   - For production: `iCloud.com.yourcompany.ZenFocus`

### 1.2 Configure Info.plist
Add the following keys to your `Info.plist`:

```xml
<key>NSUbiquitousContainers</key>
<dict>
    <key>iCloud.com.yourcompany.ZenFocus</key>
    <dict>
        <key>NSUbiquitousContainerIsDocumentScopePublic</key>
        <true/>
        <key>NSUbiquitousContainerName</key>
        <string>ZenFocus</string>
        <key>NSUbiquitousContainerSupportedFolderLevels</key>
        <string>Any</string>
    </dict>
</dict>
```

### 1.3 Enable Background Modes (for CloudKit sync)
1. In **Signing & Capabilities**, add **Background Modes**
2. Check:
   - ☑️ Remote notifications

## Step 2: CloudKit Dashboard Configuration

### 2.1 Access CloudKit Dashboard
1. Go to [CloudKit Dashboard](https://icloud.developer.apple.com/dashboard)
2. Sign in with your Apple Developer account
3. Select your app container: `iCloud.com.yourcompany.ZenFocus`

### 2.2 Create Record Types
Create the following record types in the Development environment:

#### User Record Type
- **Record Type Name**: `User`
- **Fields**:
  - `userIdentifier` (String, indexed)
  - `displayName` (String)
  - `coins` (Int64)
  - `streak` (Int64)
  - `friends` (Reference List)
  - `gardenDataURL` (Asset)
  - `outfit` (String) // JSON serialized
  - `createdAt` (Date/Time)
  - `lastUpdated` (Date/Time)

#### Challenge Record Type
- **Record Type Name**: `Challenge`
- **Fields**:
  - `title` (String)
  - `description` (String)
  - `reward` (Int64)
  - `assignedTo` (Reference to User)
  - `createdBy` (Reference to User)
  - `completed` (Int64) // 0 = pending, 1 = completed, 2 = failed
  - `createdAt` (Date/Time)
  - `completedAt` (Date/Time)
  - `challengeType` (String)
  - `targetValue` (Int64)

#### Transaction Record Type
- **Record Type Name**: `Transaction`
- **Fields**:
  - `userRef` (Reference to User)
  - `transactionType` (String) // "earn", "spend"
  - `itemName` (String)
  - `amount` (Int64)
  - `createdAt` (Date/Time)
  - `metadata` (String) // JSON for additional data

#### ScreenTime Record Type
- **Record Type Name**: `ScreenTime`
- **Fields**:
  - `userRef` (Reference to User)
  - `appName` (String, indexed)
  - `limitMinutes` (Int64)
  - `timeUsedMinutes` (Int64)
  - `date` (Date/Time, indexed)
  - `createdAt` (Date/Time)

### 2.3 Set Up Indexes
Create indexes for efficient queries:
- `User.userIdentifier` - Queryable, Searchable
- `Challenge.assignedTo` - Queryable
- `Challenge.createdBy` - Queryable
- `Transaction.userRef` - Queryable
- `ScreenTime.userRef` - Queryable
- `ScreenTime.appName` - Queryable
- `ScreenTime.date` - Sortable

### 2.4 Security Roles
Configure security roles in CloudKit Dashboard:

#### Private Database
- **World**: No access (default)
- **Authenticated**: Read/Write own records
- **Creator**: Full access to own records

#### Public Database
- **World**: Read only
- **Authenticated**: Create records
- **Creator**: Full access

### 2.5 Deploy to Production
Once testing is complete:
1. Go to CloudKit Dashboard
2. Click **Deploy Schema Changes**
3. Deploy from Development to Production

## Step 3: Xcode Cloud Setup

### 3.1 Prerequisites
- Apple Developer Program membership
- Repository hosted on GitHub, GitLab, or Bitbucket
- Xcode 13+ with cloud capabilities

### 3.2 Enable Xcode Cloud
1. In Xcode, go to **Product** → **Xcode Cloud** → **Create Workflow**
2. Select your repository and branch
3. Choose workflow template or create custom

### 3.3 Workflow Configuration
Create a `.xcode-cloud` directory with workflow files (see `ci_cd_workflow.yml`)

### 3.4 Environment Variables
Set up environment variables in Xcode Cloud:
- `CLOUDKIT_CONTAINER_ID`: Your container identifier
- `CLOUDKIT_ENVIRONMENT`: `Development` or `Production`

## Step 4: Authentication Preparation (TODO)

### 4.1 Enable Sign in with Apple Capability
1. Add **Sign in with Apple** capability
2. Configure in Apple Developer Portal:
   - Enable Sign in with Apple for your App ID
   - Configure service IDs if needed

### 4.2 Future Authentication Integration Points
The following files have placeholders for authentication:
- `CloudKitManager.swift` - Uses mock user IDs
- `AuthenticationService.swift` - Placeholder service
- All CRUD operations accept `userID` parameter

### 4.3 Migration Path
When implementing authentication:
1. Implement `AuthenticationService.swift`
2. Replace all mock user IDs with authenticated user IDs
3. Update `getCurrentUserID()` to return real authenticated user
4. Add proper error handling for unauthenticated state
5. Update security roles in CloudKit Dashboard

## Step 5: Testing

### 5.1 Local Testing
1. Use Development environment
2. Test with iOS Simulator or device
3. Check CloudKit Dashboard for data

### 5.2 Production Testing
1. Deploy schema to Production
2. Use TestFlight for beta testing
3. Monitor CloudKit metrics in Dashboard

## Troubleshooting

### Common Issues
1. **Container not found**: Check container identifier spelling
2. **Permission denied**: Verify user is signed into iCloud
3. **Record not found**: Check database type (private vs public)
4. **Quota exceeded**: Monitor usage in CloudKit Dashboard

### Debug Tips
- Enable CloudKit logging: Set environment variable `CK_LOGGING_LEVEL=1`
- Use CloudKit Dashboard to manually inspect records
- Check Console.app for CloudKit errors

## Resources
- [CloudKit Documentation](https://developer.apple.com/icloud/cloudkit/)
- [Xcode Cloud Documentation](https://developer.apple.com/xcode-cloud/)
- [CloudKit Best Practices](https://developer.apple.com/documentation/cloudkit/designing_and_creating_a_cloudkit_database)
