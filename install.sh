#!/bin/bash
# Builds Screenshotter from source and installs it into /Applications.
# Needs the Xcode command line tools (xcode-select --install) on macOS 13 or newer.
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="Screenshotter"
BUILD_DIR="build"
APP="$BUILD_DIR/$APP_NAME.app"
DEST="/Applications/$APP_NAME.app"

if ! xcode-select -p >/dev/null 2>&1; then
    echo "Xcode command line tools are missing. Installing them now..."
    xcode-select --install || true
    echo "Finish the installer window, then run ./install.sh again."
    exit 1
fi

ARCH="$(uname -m)"
echo "Building $APP_NAME for $ARCH..."
rm -rf "$BUILD_DIR"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O \
    -target "$ARCH-apple-macos13.0" \
    -o "$APP/Contents/MacOS/$APP_NAME" \
    Sources/*.swift

cp Info.plist "$APP/Contents/Info.plist"
echo -n "APPL????" > "$APP/Contents/PkgInfo"

# Ad-hoc signature so the Screen Recording permission sticks between rebuilds.
codesign --force --deep --sign - "$APP"

echo "Installing to $DEST..."
osascript -e "tell application \"$APP_NAME\" to quit" >/dev/null 2>&1 || true
pkill -x "$APP_NAME" >/dev/null 2>&1 || true
sleep 0.5
rm -rf "$DEST"
cp -R "$APP" "$DEST"

echo "Starting $APP_NAME..."
open "$DEST"

cat <<MSG

Done. The camera icon is in your menu bar.

  Click it            screenshot of the display under the mouse -> clipboard
  Right-click it      Take Screenshot / Set Shortcut... / Start at Login / Quit
  Default shortcut    Ctrl+Option+Cmd+S  (change it under Set Shortcut...)

First run: macOS asks for Screen Recording permission. Allow Screenshotter,
then click the camera again.
MSG
