#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
mkdir -p dist
stage=$(mktemp -d .build/stage.XXXXXX)
app="$stage/Color Filters.app"
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
name="Color-Filters-$version"
ditto "Color Filters.app" "$app"
ln -s /Applications "$stage/Applications"
if [[ -n "${SIGN_IDENTITY:-}" ]]; then
    codesign --force --timestamp --options runtime --sign "$SIGN_IDENTITY" "$app"
else
    name="$name-local"
fi
codesign --verify --strict "$app"
dmg="dist/$name.dmg"
hdiutil create -ov -volname "Color Filters" -srcfolder "$stage" -fs HFS+ -format UDZO "$dmg"
if [[ -n "${SIGN_IDENTITY:-}" ]]; then
    codesign --timestamp --sign "$SIGN_IDENTITY" "$dmg"
    codesign --verify --strict "$dmg"
fi
hdiutil verify "$dmg"
shasum -a 256 "$dmg" > "$dmg.sha256"
echo "$dmg"