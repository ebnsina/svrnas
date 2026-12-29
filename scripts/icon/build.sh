#!/bin/bash
# Redraws AppIcon.icns from Sources/Svrnas/Mascot.swift. Run it after changing the mascot.
set -euo pipefail
cd "$(dirname "$0")/../.."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/AppIcon.iconset"
swiftc -swift-version 6 -o "$work/icon" scripts/icon/main.swift Sources/Svrnas/Mascot.swift
"$work/icon" "$work/AppIcon.iconset"
iconutil -c icns -o AppIcon.icns "$work/AppIcon.iconset"
