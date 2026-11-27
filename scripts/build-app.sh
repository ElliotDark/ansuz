#!/bin/zsh
# Builds dist/QuadCast.app.
#   --universal   build for Apple silicon and Intel (needs Xcode)
#   --install     copy the app to /Applications
#   VERSION=x.y.z sets the version number
set -e
cd "$(dirname "$0")/.."

version=${VERSION:-1.0.0}
install=0
flags=(-c release)
for argument in "$@"; do
  case $argument in
    --universal) flags+=(--arch arm64 --arch x86_64) ;;
    --install) install=1 ;;
    *) echo "unknown option: $argument" >&2; exit 2 ;;
  esac
done
swift build $flags
products=$(swift build $flags --show-bin-path)

APP=dist/QuadCast.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp "$products/QuadCastMenu" "$APP/Contents/MacOS/QuadCast"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>QuadCast</string>
  <key>CFBundleIdentifier</key><string>local.quadcast.menu</string>
  <key>CFBundleExecutable</key><string>QuadCast</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force -s - "$APP"

if (( install )); then
  pkill -x QuadCast || true
  rm -rf /Applications/QuadCast.app
  ditto "$APP" /Applications/QuadCast.app
  echo "Installed /Applications/QuadCast.app"
fi
echo "Built $APP"
