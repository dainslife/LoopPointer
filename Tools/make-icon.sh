#!/bin/zsh
# Logo.swift의 그림으로 Resources/AppIcon.icns를 다시 만든다.
set -euo pipefail
cd "${0:A:h}/.."
work=$(mktemp -d)
mkdir "$work/AppIcon.iconset"
swiftc Sources/LoopPointer/Logo.swift Tools/main.swift -o "$work/make-icon"
"$work/make-icon" "$work/AppIcon.iconset"
mkdir -p Resources
iconutil -c icns "$work/AppIcon.iconset" -o Resources/AppIcon.icns
cp "$work/AppIcon.iconset/icon_128x128@2x.png" Resources/icon.png
rm -rf "$work"
