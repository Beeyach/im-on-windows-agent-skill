#!/usr/bin/env bash
# Builds OpalTest-unsigned.ipa for uploading to Signulous (or any signing service).
# Run on a Mac with Xcode installed. Requires: brew install xcodegen
set -euo pipefail
cd "$(dirname "$0")"

command -v xcodegen >/dev/null 2>&1 || {
    echo "xcodegen not found. Install it with: brew install xcodegen"
    exit 1
}

xcodegen generate

xcodebuild -project OpalTest.xcodeproj -scheme OpalTest -configuration Release \
    -sdk iphoneos -derivedDataPath build \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build

APP="build/Build/Products/Release-iphoneos/OpalTest.app"

# Ad-hoc sign so the family-controls entitlement is baked into the binary's
# signature; re-signing services read existing entitlements from here.
codesign --force -s - --entitlements OpalTest/OpalTest.entitlements "$APP"

rm -rf Payload OpalTest-unsigned.ipa
mkdir Payload
cp -R "$APP" Payload/
zip -qr OpalTest-unsigned.ipa Payload
rm -rf Payload

echo ""
echo "Done -> ios/OpalTest-unsigned.ipa"
echo "Upload this file to Signulous, sign it, install it on your iPhone."
