#!/usr/bin/env bash
set -euo pipefail
[[ "$TARGET" == aarch64-apple-darwin ]]
upstream_dir="${UPSTREAM_DIR:-upstream}"
out_dir="${OUT_DIR:-out}"
app="$upstream_dir/target/$TARGET/release/bundle/macos/OpenIDEA Custom.app"
test -x "$app/Contents/MacOS/openidea"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")" == "${TAG#v}" ]]
lipo "$app/Contents/MacOS/openidea" -verify_arch arm64
sign_identity="${MACOS_SIGN_IDENTITY:--}"
sign_args=(--force --sign "$sign_identity")
if [[ "$sign_identity" != "-" ]]; then
  if [[ -n "${MACOS_SIGN_KEYCHAIN:-}" ]]; then
    sign_args+=(--keychain "$MACOS_SIGN_KEYCHAIN")
  fi
  sign_args+=(--timestamp=none)
fi
if [[ -d "$app/Contents/Frameworks" ]]; then
  for fw in "$app/Contents/Frameworks"/*.framework "$app/Contents/Frameworks"/*.dylib; do
    [[ -e "$fw" ]] || continue
    codesign "${sign_args[@]}" "$fw"
  done
fi
codesign "${sign_args[@]}" --entitlements "$upstream_dir/src-tauri/Entitlements.plist" "$app"
codesign --verify --deep --strict "$app"
if [[ "$sign_identity" != "-" ]]; then
  req=$(codesign -d -r- "$app" 2>&1)
  echo "$req"
  if grep -q 'cdhash' <<< "$req"; then
    echo 'Expected fixed certificate designated requirement, got cdhash' >&2
    exit 1
  fi
fi
stage_root=$(mktemp -d "${RUNNER_TEMP:-/tmp}/openidea-pkg.XXXXXX")
trap 'rm -rf "$stage_root"' EXIT
mkdir -p "$out_dir" "$stage_root/image"
ditto "$app" "$stage_root/image/OpenIDEA Custom.app"
ln -s /Applications "$stage_root/image/Applications"
cp "$upstream_dir/LICENSE" "$upstream_dir/NOTICE" "$upstream_dir/THIRD_PARTY_LICENSES.md" "$stage_root/image/"
cp NOTICE.custom "$stage_root/image/"
file="OpenIDEA-Custom-$TAG-arm64.dmg"
rm -f "$out_dir/$file"
hdiutil create -volname 'OpenIDEA Custom' -srcfolder "$stage_root/image" -format UDZO "$out_dir/$file"
hdiutil verify "$out_dir/$file"

tarball="OpenIDEA-Custom-$TAG-arm64.app.tar.gz"
rm -f "$out_dir/$tarball" "$out_dir/$tarball.sig"
if [[ -n "${TAURI_SIGNING_PRIVATE_KEY:-}" || -n "${TAURI_SIGNING_PRIVATE_KEY_PATH:-}" ]]; then
  COPYFILE_DISABLE=1 tar -czf "$out_dir/$tarball" -C "$stage_root/image" "OpenIDEA Custom.app"
  abs_tarball=$(cd "$out_dir" && pwd)/"$tarball"
  (cd "$upstream_dir" && TAURI_SIGNING_PRIVATE_KEY_PASSWORD="${TAURI_SIGNING_PRIVATE_KEY_PASSWORD:-}" pnpm exec tauri signer sign --app-version "${TAG#v}" "$abs_tarball" < /dev/null)
  test -s "$out_dir/$tarball.sig"
fi

(cd "$out_dir" && shasum -a 256 "$file" > SHA256SUMS)
