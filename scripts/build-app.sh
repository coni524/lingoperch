#!/bin/bash
# Builds LingoPerch.app in build/.
#   scripts/build-app.sh            build and sign
#   scripts/build-app.sh --install  also copy to /Applications and relaunch
#   scripts/build-app.sh --appstore PROFILE
#                                   build for the Mac App Store and write build/LingoPerch.pkg
#
# The app is signed with the App Sandbox entitlement (scripts/LingoPerch.entitlements), as
# required by the Mac App Store. Selected text arrives through the service registered with
# NSServices in Info.plist, "Translate with LingoPerch" (localized per language in
# ServicesMenu.strings). The service only receives text (no NSReturnTypes), and an empty
# NSRequiredContext shows it in the Services menu by default. No default shortcut
# (NSKeyEquivalent) is set: a key equivalent is a character, and a fixed one is awkward on
# some keyboard layouts. The user assigns a shortcut in System Settings.
#
# UI strings: scripts/make-strings.py generates one .lproj per language.
#
# Set CODESIGN_IDENTITY to choose the signing certificate. Without it, the script looks for
# "Developer ID Application" in the keychain and falls back to ad hoc signing (-).
#
# --appstore takes a "Mac App Store Connect" provisioning profile for the bundle ID. The app
# is signed with "Apple Distribution" and the package with "3rd Party Mac Developer
# Installer" (override with CODESIGN_IDENTITY and INSTALLER_IDENTITY). BUILD_NUMBER sets
# CFBundleVersion and must increase with every upload of the same VERSION.
set -euo pipefail
cd "$(dirname "$0")/.."

APP_NAME="LingoPerch"
BUNDLE_ID="${BUNDLE_ID:-io.github.coni524.lingoperch}"
VERSION="${VERSION:-1.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
APP="build/${APP_NAME}.app"

MODE="${1:-}"
PROFILE=""
if [ "$MODE" = "--appstore" ]; then
  PROFILE="${2:-}"
  if [ ! -f "$PROFILE" ]; then
    echo "Usage: scripts/build-app.sh --appstore PROFILE" >&2
    exit 1
  fi
fi

swift build -c release
BIN="$(swift build -c release --show-bin-path)/${APP_NAME}"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$BIN" "$APP/Contents/MacOS/${APP_NAME}"

python3 scripts/make-strings.py "$APP/Contents/Resources"
# Privacy manifest (required for Mac App Store submission). Declares the reason for using UserDefaults.
cp scripts/PrivacyInfo.xcprivacy "$APP/Contents/Resources/PrivacyInfo.xcprivacy"
# App icon. Rebuild it with scripts/make-icon.sh when the artwork changes.
cp assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>${APP_NAME}</string>
  <key>CFBundleDisplayName</key><string>${APP_NAME}</string>
  <key>CFBundleExecutable</key><string>${APP_NAME}</string>
  <key>CFBundleIdentifier</key><string>${BUNDLE_ID}</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundleVersion</key><string>${BUILD_NUMBER}</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>LSMinimumSystemVersion</key><string>27.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
  <key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
  <key>NSHumanReadableCopyright</key><string>Copyright © 2026 coni524</string>
  <key>ITSAppUsesNonExemptEncryption</key><false/>
  <key>NSServices</key>
  <array>
    <dict>
      <key>NSMenuItem</key><dict><key>default</key><string>Translate with ${APP_NAME}</string></dict>
      <key>NSMessage</key><string>translateService</string>
      <key>NSPortName</key><string>${APP_NAME}</string>
      <key>NSSendTypes</key>
      <array><string>public.utf8-plain-text</string><string>NSStringPboardType</string></array>
      <key>NSRequiredContext</key><dict/>
    </dict>
  </array>
</dict>
</plist>
PLIST

find_identity() {
  security find-identity -v | awk -v name="$1" 'index($0, name) {print $2; exit}'
}

if [ "$MODE" = "--appstore" ]; then
  IDENTITY="${CODESIGN_IDENTITY:-$(find_identity "Apple Distribution")}"
  INSTALLER="${INSTALLER_IDENTITY:-$(find_identity "3rd Party Mac Developer Installer")}"
  if [ -z "$IDENTITY" ] || [ -z "$INSTALLER" ]; then
    echo "Aborted: Apple Distribution or 3rd Party Mac Developer Installer certificate not found" >&2
    exit 1
  fi
  WORK="$(mktemp -d)"
  trap 'rm -rf "$WORK"' EXIT
  security cms -D -i "$PROFILE" > "$WORK/profile.plist"
  APP_ID="$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.application-identifier" "$WORK/profile.plist")"
  TEAM_ID="$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.developer.team-identifier" "$WORK/profile.plist")"
  if [ "$APP_ID" != "${TEAM_ID}.${BUNDLE_ID}" ]; then
    echo "Aborted: the profile is for $APP_ID, not ${TEAM_ID}.${BUNDLE_ID}" >&2
    exit 1
  fi
  # App Store builds also carry the application and team identifiers from the profile.
  cp scripts/LingoPerch.entitlements "$WORK/appstore.entitlements"
  /usr/libexec/PlistBuddy -c "Add :com.apple.application-identifier string $APP_ID" "$WORK/appstore.entitlements"
  /usr/libexec/PlistBuddy -c "Add :com.apple.developer.team-identifier string $TEAM_ID" "$WORK/appstore.entitlements"
  cp "$PROFILE" "$APP/Contents/embedded.provisionprofile"
  # A downloaded profile carries com.apple.quarantine, which App Store Connect rejects.
  xattr -cr "$APP"
  codesign --force --options runtime --timestamp --entitlements "$WORK/appstore.entitlements" --identifier "$BUNDLE_ID" --sign "$IDENTITY" "$APP"
  codesign --verify --strict --verbose=2 "$APP"
  PKG="build/${APP_NAME}.pkg"
  rm -f "$PKG"
  productbuild --component "$APP" /Applications --sign "$INSTALLER" "$PKG"
  pkgutil --check-signature "$PKG"
  echo "Done: $PKG (version $VERSION, build $BUILD_NUMBER)"
  exit 0
fi

IDENTITY="${CODESIGN_IDENTITY:-$(find_identity "Developer ID Application")}"
if [ -n "$IDENTITY" ]; then
  codesign --force --options runtime --timestamp=none --entitlements scripts/LingoPerch.entitlements --identifier "$BUNDLE_ID" --sign "$IDENTITY" "$APP"
  echo "Signed: Developer ID / specified certificate"
else
  codesign --force --entitlements scripts/LingoPerch.entitlements --identifier "$BUNDLE_ID" --sign - "$APP"
  echo "Signed: ad hoc"
fi

echo "Done: $APP"

if [ "$MODE" = "--install" ]; then
  # Never quit or replace a different app that has the same name.
  DEST="/Applications/${APP_NAME}.app"
  if [ -d "$DEST" ]; then
    INSTALLED_ID="$(/usr/bin/defaults read "$DEST/Contents/Info" CFBundleIdentifier 2>/dev/null || true)"
    if [ "$INSTALLED_ID" != "$BUNDLE_ID" ]; then
      echo "Aborted: $DEST is a different app (bundle ID: ${INSTALLED_ID:-unknown})" >&2
      exit 1
    fi
  fi
  pkill -x "$APP_NAME" 2>/dev/null || true
  rm -rf "/Applications/${APP_NAME}.app"
  cp -R "$APP" "/Applications/${APP_NAME}.app"
  open "/Applications/${APP_NAME}.app"
  echo "Installed and launched: /Applications/${APP_NAME}.app"
fi
