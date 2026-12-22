#!/usr/bin/env bash
set -euo pipefail
[[ "$TARGET" == aarch64-apple-darwin ]]
app="upstream/target/$TARGET/release/bundle/macos/OpenIDEA Custom.app"
test -x "$app/Contents/MacOS/openidea"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")" == "${TAG#v}" ]]
lipo -verify_arch arm64 "$app/Contents/MacOS/openidea"
codesign --force --sign - --entitlements upstream/src-tauri/Entitlements.plist "$app"
codesign --verify --deep --strict "$app"
mkdir -p out "$RUNNER_TEMP/image"
ditto "$app" "$RUNNER_TEMP/image/OpenIDEA Custom.app"
ln -s /Applications "$RUNNER_TEMP/image/Applications"
cp upstream/LICENSE upstream/NOTICE upstream/THIRD_PARTY_LICENSES.md "$RUNNER_TEMP/image/"
cp NOTICE.custom "$RUNNER_TEMP/image/"
file="OpenIDEA-Custom-$TAG-arm64.dmg"
hdiutil create -volname 'OpenIDEA Custom' -srcfolder "$RUNNER_TEMP/image" -format UDZO "out/$file"
hdiutil verify "out/$file"
(cd out && shasum -a 256 "$file" > SHA256SUMS)
