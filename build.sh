#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app="Color Filters.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" .build
minimum=$(plutil -extract LSMinimumSystemVersion raw Info.plist)
for arch in arm64 x86_64; do
    xcrun swiftc -target "$arch-apple-macos$minimum" -O -parse-as-library \
        -module-cache-path .build/cache -import-objc-header Filters.h \
        -framework MediaAccessibility ColorFilters.swift -o ".build/$arch"
done
xcrun lipo -create .build/arm64 .build/x86_64 -output "$app/Contents/MacOS/ColorFilters"
cp Info.plist "$app/Contents/"
cp AppIcon.icns "$app/Contents/Resources/"
codesign --force --sign - "$app"
codesign --verify --strict "$app"