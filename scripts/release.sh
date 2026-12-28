#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="NotchPomo"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
ICON_PATH="$ROOT_DIR/Resources/AppIcon.icns"

cd "$ROOT_DIR"

VERSION="$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$ROOT_DIR/Info.plist")"
DMG_NAME="$APP_NAME-$VERSION.dmg"
DMG_PATH="$DIST_DIR/$DMG_NAME"
STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/notchpomo-dmg.XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

echo "1/4 Generating AppIcon.icns..."
mkdir -p "$ROOT_DIR/Resources"
swift "$ROOT_DIR/scripts/generate-icon.swift" "$ICON_PATH"

echo "2/4 Building $APP_NAME v$VERSION..."
"$ROOT_DIR/scripts/build-app.sh"

echo "3/4 Staging drag-to-Applications DMG..."
cp -R "$APP_BUNDLE" "$STAGE_DIR/$APP_NAME.app"
ln -s /Applications "$STAGE_DIR/Applications"

rm -f "$DMG_PATH"
hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$STAGE_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH" >/dev/null

echo "4/4 Computing SHA-256 checksum..."
SHA256="$(shasum -a 256 "$DMG_PATH" | awk '{print $1}')"
SIZE="$(du -h "$DMG_PATH" | awk '{print $1}')"

echo ""
echo "Release ready!"
echo "  App:     $APP_BUNDLE"
echo "  DMG:     $DMG_PATH ($SIZE)"
echo "  SHA-256: $SHA256"
echo ""
echo "Upload $DMG_NAME to GitHub Releases and note the Gatekeeper tip for first-time users:"
echo "  xattr -cr /Applications/$APP_NAME.app"
