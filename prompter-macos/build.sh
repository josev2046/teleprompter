#!/usr/bin/env bash
# Build Prompter.
#   ./build.sh          builds build/Prompter (command-line binary)
#   ./build.sh --app    also wraps it in build/Prompter.app (no Dock icon)
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p build
swiftc -O src/Prompter.swift -o build/Prompter
echo "Built build/Prompter"

if [[ "${1:-}" == "--app" ]]; then
  APP="build/Prompter.app"
  rm -rf "$APP"
  mkdir -p "$APP/Contents/MacOS"
  cp build/Prompter "$APP/Contents/MacOS/Prompter"

  cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>Prompter</string>
    <key>CFBundleIdentifier</key><string>com.example.prompter</string>
    <key>CFBundleName</key><string>Prompter</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.2.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

  # Ad-hoc signature so the bundle launches cleanly on Apple silicon.
  codesign --force --sign - "$APP" >/dev/null 2>&1 || true
  echo "Built $APP"
fi
