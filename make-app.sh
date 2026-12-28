#!/usr/bin/env bash
# Builds "Agent Terminal.app" beside this script. Signed for this Mac only.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
(cd app && taskpolicy -c utility blood build bterm.main -o ../agent-terminal)
A="Agent Terminal.app/Contents"
mkdir -p "$A/MacOS" "$A/Resources"
cp agent-terminal "$A/MacOS/agent-terminal.new" && mv -f "$A/MacOS/agent-terminal.new" "$A/MacOS/agent-terminal"
cp icon/AppIcon.icns "$A/Resources/AppIcon.icns"
cat > "$A/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Agent Terminal</string>
<key>CFBundleDisplayName</key><string>Agent Terminal</string>
<key>CFBundleIdentifier</key><string>local.agent-terminal</string>
<key>CFBundleExecutable</key><string>agent-terminal</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
codesign --force --sign - "Agent Terminal.app"
echo "made: $PWD/Agent Terminal.app"
