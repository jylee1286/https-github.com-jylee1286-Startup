#!/bin/sh

#  ci_post_xcodebuild.sh
#  Startup
#
#  Xcode Cloud post-build script
#  This script runs after xcodebuild completes successfully
#
#  Created by Jeremy Lee on 11/14/25.

set -e # Exit on error

echo "📦 Starting Xcode Cloud post-build script..."

# Get build information
echo "📊 Build Information:"
echo "   Scheme: ${CI_WORKFLOW}"
echo "   Branch: ${CI_BRANCH}"
echo "   Build Number: ${CI_BUILD_NUMBER}"

# TODO: Add post-build tasks here
# Examples:
# - Upload build artifacts
# - Send notifications
# - Update version tracking
# - Deploy to TestFlight (handled by Xcode Cloud automatically)

# Generate build report
echo "📝 Generating build report..."
BUILD_REPORT_FILE="${CI_WORKSPACE}/build_report.txt"
cat > "$BUILD_REPORT_FILE" << EOF
Build Report
============
Date: $(date)
Scheme: ${CI_WORKFLOW}
Branch: ${CI_BRANCH}
Build Number: ${CI_BUILD_NUMBER}
Xcode Version: $(xcodebuild -version | head -n 1)
macOS Version: $(sw_vers -productVersion)
CloudKit Container: ${CLOUDKIT_CONTAINER_ID}
CloudKit Environment: ${CLOUDKIT_ENVIRONMENT}
EOF

echo "   Report saved to: $BUILD_REPORT_FILE"

# Success notification
echo "✅ Post-build script completed successfully"
echo "🎉 Build succeeded!"

exit 0
