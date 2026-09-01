#!/usr/bin/env bash
# Builds LittleLock-unsigned.ipa for uploading to Signulous (or any signing service).
# Run on a Mac with Xcode installed. Requires: brew install xcodegen
set -euo pipefail
cd "$(dirname "$0")"

command -v xcodegen >/dev/null 2>&1 || {
    echo "xcodegen not found. Install it with: brew install xcodegen"
    exit 1
}

xcodegen generate

xcodebuild -project LittleLock.xcodeproj -scheme LittleLock -configuration Release \
    -sdk iphoneos -derivedDataPath build \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build

APP="build/Build/Products/Release-iphoneos/LittleLock.app"

# Ad-hoc sign so the family-controls entitlement is baked into the binary's
# signature; re-signing services read existing entitlements from here.
codesign --force -s - --entitlements LittleLock/LittleLock.entitlements "$APP"

rm -rf Payload LittleLock-unsigned.ipa
mkdir Payload
cp -R "$APP" Payload/
zip -qr LittleLock-unsigned.ipa Payload
rm -rf Payload

echo ""
echo "Done -> ios/LittleLock-unsigned.ipa"
echo "Upload this file to Signulous, sign it, install it OVER the existing app."
