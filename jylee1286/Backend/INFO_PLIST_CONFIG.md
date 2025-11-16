# Info.plist Configuration for CloudKit

## Required Keys for CloudKit Integration

Add the following keys to your `Info.plist` file to enable CloudKit functionality in your ZenFocus app.

## Method 1: Using Xcode Property List Editor

1. Open `Info.plist` in Xcode
2. Right-click and select **Add Row**
3. Add each key below with the corresponding type and value

## Method 2: Direct XML Editing

Open `Info.plist` as **Source Code** and add the following:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Existing keys... -->

    <!-- CloudKit Container Configuration -->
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

    <!-- Background Modes for CloudKit Sync -->
    <key>UIBackgroundModes</key>
    <array>
        <string>remote-notification</string>
    </array>

    <!-- Privacy Descriptions (Required for iOS) -->
    <key>NSUserTrackingUsageDescription</key>
    <string>We use this to track your screen time and help you meet your goals.</string>

    <!-- Future: Sign in with Apple (Add when implementing authentication) -->
    <!--
    <key>NSAppleIDUsageDescription</key>
    <string>Sign in with your Apple ID to sync your data across devices.</string>
    -->

</dict>
</plist>
```

## Key Explanations

### NSUbiquitousContainers
Defines your CloudKit container configuration.

- **Container ID**: `iCloud.com.yourcompany.ZenFocus`
  - Replace `yourcompany` with your actual bundle identifier prefix
  - Must match the container ID in Xcode capabilities
  - Format: `iCloud.<reverse-domain-name>`

- **NSUbiquitousContainerIsDocumentScopePublic**: `true`
  - Allows public read access to documents (if needed)
  - Set to `false` for completely private containers

- **NSUbiquitousContainerName**: `ZenFocus`
  - Display name for the container
  - Shown to users in iCloud settings

- **NSUbiquitousContainerSupportedFolderLevels**: `Any`
  - Supports any folder structure in the container
  - Alternative values: `None`, `One`

### UIBackgroundModes
Enables background sync for CloudKit.

- **remote-notification**
  - Required for CloudKit push notifications
  - Allows app to sync in background
  - Must also be enabled in Capabilities

### Privacy Descriptions
Required for App Store submission.

- **NSUserTrackingUsageDescription**
  - Explains why app tracks screen time
  - Customize message for your use case
  - Required if tracking user data

## For Future Authentication

When implementing Sign in with Apple, add:

```xml
<key>NSAppleIDUsageDescription</key>
<string>Sign in with your Apple ID to sync your data across devices.</string>
```

## Container Identifier Configuration

### Development Environment
For development and testing:
```xml
<key>iCloud.com.yourcompany.ZenFocus.dev</key>
```

### Production Environment
For App Store release:
```xml
<key>iCloud.com.yourcompany.ZenFocus</key>
```

You can configure both and switch via build configurations:

```xml
<!-- In Debug configuration -->
<key>NSUbiquitousContainers</key>
<dict>
    <key>iCloud.com.yourcompany.ZenFocus.dev</key>
    <dict>
        <!-- config... -->
    </dict>
</dict>

<!-- In Release configuration -->
<key>NSUbiquitousContainers</key>
<dict>
    <key>iCloud.com.yourcompany.ZenFocus</key>
    <dict>
        <!-- config... -->
    </dict>
</dict>
```

## Verification

After adding these keys:

1. **Clean Build Folder**: ⇧⌘K
2. **Build Project**: ⌘B
3. **Run on Device/Simulator**: ⌘R
4. **Check Console** for CloudKit initialization messages

## Common Issues

### Issue: "Container not found"
**Solution**: Verify container ID matches exactly in:
- Info.plist
- Xcode Capabilities
- CloudKit Dashboard

### Issue: "CloudKit not available"
**Solution**:
- Sign in to iCloud on device/simulator
- Enable iCloud Drive in Settings
- Check network connection

### Issue: "Permission denied"
**Solution**:
- Verify privacy descriptions are present
- Check CloudKit permissions in Settings
- Ensure iCloud capability is enabled

## Complete Example Info.plist

Here's a complete working example:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>ZenFocus</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$(PRODUCT_NAME)</string>
    <key>CFBundlePackageType</key>
    <string>$(PRODUCT_BUNDLE_PACKAGE_TYPE)</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <true/>
    </dict>
    <key>UILaunchScreen</key>
    <dict/>
    <key>UIRequiredDeviceCapabilities</key>
    <array>
        <string>armv7</string>
    </array>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
    <key>UISupportedInterfaceOrientations~ipad</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationPortraitUpsideDown</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>

    <!-- CloudKit Configuration -->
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

    <key>UIBackgroundModes</key>
    <array>
        <string>remote-notification</string>
    </array>

    <key>NSUserTrackingUsageDescription</key>
    <string>We track your app usage to help you achieve your screen time goals.</string>

</dict>
</plist>
```

## Next Steps

1. Add these keys to your Info.plist
2. Replace `com.yourcompany` with your actual bundle ID prefix
3. Enable CloudKit in Xcode Capabilities
4. Build and run your app
5. Verify CloudKit initialization in console

For more information, see [CLOUDKIT_SETUP.md](./CLOUDKIT_SETUP.md).
