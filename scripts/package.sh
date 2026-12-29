#!/bin/bash
# Builds dist/BingWallpaper-<version>.dmg, signed with Developer ID and notarized by Apple.
# Usage: NOTARY_APPLE_ID=... NOTARY_PASSWORD=... [BUILD_NUMBER=1] scripts/package.sh <version>
# Set SKIP_NOTARIZATION=1 for a local signed build that is not notarized.
set -euo pipefail
cd "$(dirname "$0")/.."

version="${1:?Usage: scripts/package.sh <version>}"
[[ "$version" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]] || { echo "Invalid version: $version" >&2; exit 1; }
team=N4Z388PVQT
if [[ "${SKIP_NOTARIZATION:-0}" != 1 ]]; then
  : "${NOTARY_APPLE_ID:?Set NOTARY_APPLE_ID}" "${NOTARY_PASSWORD:?Set NOTARY_PASSWORD}"
fi

notarize() { # <file to submit> <file to staple>
  [[ "${SKIP_NOTARIZATION:-0}" != 1 ]] || return 0
  # notarytool may exit 0 for a rejected file; stapling then fails because there is no ticket.
  xcrun notarytool submit "$1" --wait --timeout 30m \
    --apple-id "$NOTARY_APPLE_ID" --team-id "$team" --password "$NOTARY_PASSWORD"
  # The ticket can take a moment to become available.
  for attempt in 1 2 3 4 5; do
    xcrun stapler staple "$2" && return 0
    sleep $((attempt * 5))
  done
  return 1
}

rm -rf build dist
mkdir -p build/dmg dist
xcodebuild build -quiet \
  -project BingWallpaper.xcodeproj -scheme BingWallpaper -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath build/derived \
  MARKETING_VERSION="$version" CURRENT_PROJECT_VERSION="${BUILD_NUMBER:-1}" \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="Developer ID Application" DEVELOPMENT_TEAM="$team" \
  CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO OTHER_CODE_SIGN_FLAGS=--timestamp

app=build/dmg/BingWallpaper.app
dmg="dist/BingWallpaper-$version.dmg"
ditto build/derived/Build/Products/Release/BingWallpaper.app "$app"
codesign --verify --strict --verbose=2 "$app"

# Staple the app as well, so it opens offline after it was copied out of the DMG.
ditto -c -k --keepParent "$app" build/app.zip
notarize build/app.zip "$app"

ln -s /Applications build/dmg/Applications
hdiutil create -volname BingWallpaper -srcfolder build/dmg -ov -format UDZO "$dmg"
codesign --timestamp --sign "Developer ID Application" "$dmg"
notarize "$dmg" "$dmg"

if [[ "${SKIP_NOTARIZATION:-0}" != 1 ]]; then
  spctl --assess --type execute --verbose=2 "$app"
  spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"
fi
echo "Created $dmg"
