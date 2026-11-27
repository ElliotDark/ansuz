#!/bin/zsh
# Regenerates assets/AppIcon.icns. Run after changing the icon artwork.
set -e
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc -o "$work/draw" Sources/QuadCastMenu/Style/RuneMark.swift scripts/icon/main.swift
"$work/draw" "$work/AppIcon.iconset"
mkdir -p assets
iconutil -c icns "$work/AppIcon.iconset" -o assets/AppIcon.icns
mkdir -p docs
cp "$work/AppIcon.iconset/icon_512x512.png" docs/icon.png
echo "Wrote assets/AppIcon.icns"
