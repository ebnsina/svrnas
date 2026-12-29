#!/bin/bash
# Builds dist/Svrnas.app. With --install, also copies it to /Applications and opens it.
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release
app=dist/Svrnas.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp .build/release/Svrnas "$app/Contents/MacOS/"
cp Info.plist "$app/Contents/"
cp AppIcon.icns "$app/Contents/Resources/"
codesign --force --sign - "$app"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x Svrnas || true
  rm -rf /Applications/Svrnas.app
  cp -R "$app" /Applications/
  open /Applications/Svrnas.app
fi
