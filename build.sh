#!/bin/bash
# Builds build/Screenshotter.app as a universal (arm64 + x86_64) ad-hoc signed bundle.
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Screenshotter"
BUILD_DIR="build"
APP="$BUILD_DIR/$APP_NAME.app"

rm -rf "$BUILD_DIR"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

for ARCH in arm64 x86_64; do
    echo "Compiling for $ARCH..."
    swiftc -O -target "$ARCH-apple-macos13.0" \
        -o "$BUILD_DIR/$APP_NAME-$ARCH" Sources/*.swift
done
lipo -create "$BUILD_DIR/$APP_NAME-arm64" "$BUILD_DIR/$APP_NAME-x86_64" \
    -output "$APP/Contents/MacOS/$APP_NAME"
rm -f "$BUILD_DIR/$APP_NAME-arm64" "$BUILD_DIR/$APP_NAME-x86_64"

cp Info.plist "$APP/Contents/Info.plist"
echo -n "APPL????" > "$APP/Contents/PkgInfo"

# Ad-hoc signature so the Screen Recording permission sticks between rebuilds.
codesign --force --deep --sign - "$APP"
echo "Built $APP"
