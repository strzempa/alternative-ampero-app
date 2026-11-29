#!/bin/sh
# One-time setup on a Mac with Flutter installed: generates the macOS runner (not in git yet),
# lets the app read Ampero Editor's catalog and run the local MCP server, copies the library.
set -e
cd "$(dirname "$0")/.."
flutter create --platforms=macos --project-name alternative_ampero_app --org org.alternativeampero .
# The app reads /Library/Application Support/Hotone/... and serves MCP on 127.0.0.1:
# no App Sandbox for this developer build (same as running the CLI server).
for f in macos/Runner/DebugProfile.entitlements macos/Runner/Release.entitlements; do
  /usr/libexec/PlistBuddy -c "Set :com.apple.security.app-sandbox false" "$f"
done
# flutter create writes a sample test; ours is in test/app_test.dart
rm -f test/widget_test.dart
sh tool/sync_library.sh
flutter pub get
echo "ready: flutter run -d macos"
