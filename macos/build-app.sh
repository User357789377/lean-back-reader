#!/usr/bin/env bash
set -euo pipefail

# Build a native, zero-background macOS .app bundle in /Applications/Lean-Back Reader.app
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_PATH="/Applications/Lean-Back Reader.app"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cat > "$TMP_DIR/launcher.applescript" <<'EOF'
on run
	set readerUrl to "file:///Applications/Lean-Back%20Reader.app/Contents/Resources/index.html"
	tell application "Safari"
		activate
		set foundTab to false
		repeat with w in windows
			repeat with t in tabs of w
				try
					if (URL of t as text) contains "Lean-Back%20Reader.app" then
						set current tab of w to t
						set index of w to 1
						set foundTab to true
						exit repeat
					end if
				end try
			end repeat
			if foundTab then exit repeat
		end repeat
		if not foundTab then
			open location readerUrl
		end if
	end tell
end run
EOF

sips -z 128 128 "$SCRIPT_DIR/icon.png" --out "$TMP_DIR/icon_128.png" >/dev/null
sips -z 256 256 "$SCRIPT_DIR/icon.png" --out "$TMP_DIR/icon_256.png" >/dev/null
sips -z 512 512 "$SCRIPT_DIR/icon.png" --out "$TMP_DIR/icon_512.png" >/dev/null
cp "$SCRIPT_DIR/icon.png" "$TMP_DIR/icon_1024.png"
python3 - "$TMP_DIR" <<'PY'
import struct, sys, os
d = sys.argv[1]
chunks = [
    (b'ic07', os.path.join(d, 'icon_128.png')),
    (b'ic08', os.path.join(d, 'icon_256.png')),
    (b'ic09', os.path.join(d, 'icon_512.png')),
    (b'ic10', os.path.join(d, 'icon_1024.png')),
]
body = b''.join(t + struct.pack('>I', len(data) + 8) + data for t, p in chunks for data in [open(p, 'rb').read()])
with open(os.path.join(d, 'applet.icns'), 'wb') as f:
    f.write(b'icns' + struct.pack('>I', len(body) + 8) + body)
PY

rm -rf "$APP_PATH"
osacompile -o "$APP_PATH" "$TMP_DIR/launcher.applescript"
cp "$ROOT_DIR/index.html" "$APP_PATH/Contents/Resources/index.html"
cp "$ROOT_DIR/parchment-note.png" "$APP_PATH/Contents/Resources/parchment-note.png"
cp "$ROOT_DIR/crumple-ball.png" "$APP_PATH/Contents/Resources/crumple-ball.png"
cp "$SCRIPT_DIR/save-reader-log.applescript" "$APP_PATH/Contents/Resources/save-reader-log.applescript"
cp "$TMP_DIR/applet.icns" "$APP_PATH/Contents/Resources/applet.icns"
rm -f "$APP_PATH/Contents/Resources/Assets.car"
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$APP_PATH/Contents/Info.plist" 2>/dev/null || true
codesign --force --deep --sign - "$APP_PATH"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP_PATH"
touch "$APP_PATH"

echo "Built: $APP_PATH"
