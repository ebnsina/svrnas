#!/bin/bash
# Builds dist/Svrnas.app for Apple silicon and Intel. With --install, also copies it to /Applications and opens it.
set -euo pipefail
cd "$(dirname "$0")/.."

build=(swift build -c release --arch arm64 --arch x86_64)
"${build[@]}"
app=dist/Svrnas.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$("${build[@]}" --show-bin-path)/Svrnas" "$app/Contents/MacOS/"
cp Info.plist "$app/Contents/"
cp AppIcon.icns "$app/Contents/Resources/"
# The hardened runtime keeps other programs from loading code into the app, which can read the passwords.
codesign --force --options runtime --sign - "$app"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x Svrnas || true
  rm -rf /Applications/Svrnas.app
  cp -R "$app" /Applications/
  open /Applications/Svrnas.app
fi
