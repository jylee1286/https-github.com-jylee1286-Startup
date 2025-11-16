#!/bin/sh

#  ci_post_clone.sh
#  Startup
#
#  Xcode Cloud post-clone script
#  This script runs after Xcode Cloud clones your repository
#
#  Created by Jeremy Lee on 11/14/25.

set -e # Exit on error

echo "🚀 Starting Xcode Cloud post-clone script..."

# Print environment info
echo "📱 Xcode version: $(xcodebuild -version)"
echo "💻 macOS version: $(sw_vers -productVersion)"

# Install dependencies (if using CocoaPods, SPM, etc.)
# Uncomment if needed:
# if [ -f "Podfile" ]; then
#     echo "📦 Installing CocoaPods dependencies..."
#     pod install
# fi

# Set up environment variables for CloudKit
echo "☁️ Setting up CloudKit environment..."
export CLOUDKIT_CONTAINER_ID="${CLOUDKIT_CONTAINER_ID:-iCloud.com.yourcompany.ZenFocus}"
export CLOUDKIT_ENVIRONMENT="${CLOUDKIT_ENVIRONMENT:-Development}"

echo "   Container: $CLOUDKIT_CONTAINER_ID"
echo "   Environment: $CLOUDKIT_ENVIRONMENT"

# TODO: Add any custom build setup here
# Examples:
# - Generate build configuration files
# - Set up API keys
# - Configure signing certificates

echo "✅ Post-clone script completed successfully"

exit 0
