#!/bin/sh
# Builds Starboard Updater, signs it as The Voxel LLC, has Apple notarize it,
# and publishes it as a GitHub release anyone can download and run.
#
#   1. Bump MARKETING_VERSION in app/project.yml, run xcodegen in app/,
#      commit, and push.
#   2. sh tools/release-app.sh             build and publish
#      sh tools/release-app.sh --dry-run   everything except publishing
#
# Needs:
#   - The GitHub CLI (brew install gh), logged in with write access.
#   - Xcode signed in to an Apple account on The Voxel LLC's team, allowed to
#     use its Developer ID certificate (cloud signing, so no local copy needed).
#   - A notarytool profile, made once with:
#       xcrun notarytool store-credentials "Voxel-Notary" \
#         --apple-id YOU --team-id 98WVU7KCBB --password APP_SPECIFIC_PASSWORD
#
# Tags are app-v<version>. The app reads this repo's releases to find firmware
# and only takes tags like v1.3, so never tag an app release that way.
set -e
cd "$(dirname "$0")/.."
repo=voxeltheater/starboard-v1
team=98WVU7KCBB
profile=${NOTARY_PROFILE:-Voxel-Notary}

dry=""
case "$1" in
  "") ;;
  --dry-run) dry=1 ;;
  *) echo "usage: sh tools/release-app.sh [--dry-run]"; exit 1 ;;
esac

version=$(sed -n 's/^ *MARKETING_VERSION: "\(.*\)"$/\1/p' app/project.yml)
[ -n "$version" ] || { echo "no MARKETING_VERSION in app/project.yml"; exit 1; }
tag="app-v$version"
commit=$(git rev-parse HEAD)

if [ -z "$dry" ]; then
  command -v gh >/dev/null || { echo "Install the GitHub CLI first: brew install gh"; exit 1; }
  if gh release view "$tag" -R "$repo" >/dev/null 2>&1; then
    echo "$tag is already published. Bump MARKETING_VERSION in app/project.yml for a new release."
    exit 1
  fi
  if [ -n "$(git status --porcelain -- app)" ]; then
    echo "Commit your app changes first, so the release matches a commit:"
    git status --short -- app
    exit 1
  fi
  git fetch -q origin
  if [ -z "$(git branch -r --contains "$commit" 2>/dev/null)" ]; then
    echo "Push commit $commit to GitHub first, so the release points at code others can see."
    exit 1
  fi
fi

out=app/build/release
rm -rf "$out"
mkdir -p "$out"
archive="$out/StarboardUpdater.xcarchive"
app="$out/export/Starboard Updater.app"
zip="$out/Starboard-Updater.zip"

echo "==> Building $version"
xcodebuild -quiet -project app/StarboardUpdater.xcodeproj -scheme StarboardUpdater \
  -configuration Release -destination "generic/platform=macOS" \
  -derivedDataPath "$out/derived" -archivePath "$archive" -allowProvisioningUpdates archive

echo "==> Signing as The Voxel LLC"
cat > "$out/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>developer-id</string>
<key>teamID</key><string>$team</string>
<key>signingStyle</key><string>automatic</string>
</dict></plist>
PLIST
xcodebuild -quiet -exportArchive -archivePath "$archive" -exportOptionsPlist "$out/ExportOptions.plist" \
  -exportPath "$out/export" -allowProvisioningUpdates

echo "==> Notarizing (usually a few minutes)"
ditto -c -k --keepParent "$app" "$out/notarize.zip"
xcrun notarytool submit "$out/notarize.zip" --keychain-profile "$profile" --wait
xcrun stapler staple "$app"

echo "==> Checking"
built=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$app/Contents/Info.plist")
[ "$built" = "$version" ] || {
  echo "The app says $built but app/project.yml says $version. Run xcodegen in app/."; exit 1; }
codesign --verify --deep --strict "$app"
xcrun stapler validate "$app"
spctl --assess --type execute -v "$app"
for f in "$app/Contents/MacOS/Starboard Updater" "$app/Contents/Helpers/picotool" "$app/Contents/Helpers/libusb-1.0.0.dylib"; do
  lipo "$f" -verify_arch arm64 x86_64 || { echo "$f isn't universal"; exit 1; }
  codesign -dvv "$f" 2>&1 | grep -q "^Authority=Developer ID Application: .*($team)" || {
    echo "$f isn't signed by The Voxel LLC"; exit 1; }
done
ditto -c -k --keepParent "$app" "$zip"

if [ -n "$dry" ]; then
  echo "Dry run: built $zip but published nothing."
  exit 0
fi

cat > "$out/notes.md" <<NOTES
The Mac app that installs firmware on Starboard V1 boards, over USB or DMX.

1. Download **Starboard-Updater.zip** below and unzip it.
2. Move **Starboard Updater** to Applications and open it.

Runs on Apple silicon and Intel Macs with macOS 14 or later. Signed by The Voxel LLC and notarized by Apple. The app downloads firmware itself, so go online once before using it on a lighting network. [How to use it](https://github.com/$repo#starboard-updater-the-app)
NOTES
gh release create "$tag" -R "$repo" --target "$commit" --latest \
  --title "Starboard Updater $version" --notes-file "$out/notes.md" "$zip"
echo "Published $tag."
