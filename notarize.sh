#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
profile=${1:?Pass a saved notarytool profile name}
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
dmg="dist/Color-Filters-$version.dmg"
codesign --verify --strict "$dmg"
xcrun notarytool submit "$dmg" --keychain-profile "$profile" --wait
xcrun stapler staple "$dmg"
shasum -a 256 "$dmg" > "$dmg.sha256"
xcrun stapler validate "$dmg"
spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"