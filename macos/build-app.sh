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

cat > "$TMP_DIR/make_icon.swift" <<'EOF'
import AppKit
import Foundation

let size: CGFloat = 1024
let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

let inset: CGFloat = 92
let cardRect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 196, cornerHeight: 196, transform: nil)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 36, color: NSColor(calibratedRed: 0.24, green: 0.16, blue: 0.10, alpha: 0.26).cgColor)
ctx.setFillColor(NSColor(calibratedRed: 0.96, green: 0.92, blue: 0.85, alpha: 1.0).cgColor)
ctx.addPath(cardPath)
ctx.fillPath()
ctx.restoreGState()

ctx.saveGState()
ctx.addPath(cardPath)
ctx.clip()
let colors = [
    NSColor(calibratedRed: 0.985, green: 0.96, blue: 0.91, alpha: 1.0).cgColor,
    NSColor(calibratedRed: 0.92, green: 0.86, blue: 0.77, alpha: 1.0).cgColor
] as CFArray
let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0])!
ctx.drawLinearGradient(gradient, start: CGPoint(x: size/2, y: size - inset), end: CGPoint(x: size/2, y: inset), options: [])

let ribbonRect = CGRect(x: 650, y: 580, width: 112, height: 360)
let ribbonPath = CGMutablePath()
ribbonPath.move(to: CGPoint(x: ribbonRect.minX, y: ribbonRect.maxY))
ribbonPath.addLine(to: CGPoint(x: ribbonRect.maxX, y: ribbonRect.maxY))
ribbonPath.addLine(to: CGPoint(x: ribbonRect.maxX, y: ribbonRect.minY))
ribbonPath.addLine(to: CGPoint(x: ribbonRect.midX, y: ribbonRect.minY + 52))
ribbonPath.addLine(to: CGPoint(x: ribbonRect.minX, y: ribbonRect.minY))
ribbonPath.closeSubpath()
ctx.setFillColor(NSColor(calibratedRed: 0.72, green: 0.33, blue: 0.165, alpha: 1.0).cgColor)
ctx.addPath(ribbonPath)
ctx.fillPath()
ctx.restoreGState()

ctx.setStrokeColor(NSColor(calibratedRed: 0.80, green: 0.72, blue: 0.61, alpha: 0.9).cgColor)
ctx.setLineWidth(8)
ctx.addPath(cardPath)
ctx.strokePath()

let inkMain = NSColor(calibratedRed: 0.20, green: 0.15, blue: 0.12, alpha: 0.92).cgColor
let inkSoft = NSColor(calibratedRed: 0.42, green: 0.35, blue: 0.29, alpha: 0.78).cgColor
let accentColor = NSColor(calibratedRed: 0.72, green: 0.33, blue: 0.165, alpha: 1.0).cgColor

ctx.setFillColor(accentColor)
ctx.addPath(CGPath(roundedRect: CGRect(x: 230, y: 610, width: 22, height: 92), cornerWidth: 11, cornerHeight: 11, transform: nil))
ctx.fillPath()

ctx.setFillColor(inkMain)
ctx.addPath(CGPath(roundedRect: CGRect(x: 280, y: 634, width: 310, height: 44), cornerWidth: 22, cornerHeight: 22, transform: nil))
ctx.fillPath()

for (y, w, color) in [(505.0, 530.0, inkMain), (415.0, 560.0, inkSoft), (325.0, 490.0, inkSoft), (235.0, 360.0, inkSoft)] {
    ctx.setFillColor(color)
    ctx.addPath(CGPath(roundedRect: CGRect(x: 230, y: y, width: w, height: 34), cornerWidth: 17, cornerHeight: 17, transform: nil))
    ctx.fillPath()
}

NSGraphicsContext.restoreGraphicsState()
let outPath = CommandLine.arguments[1]
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: outPath))
EOF

swift "$TMP_DIR/make_icon.swift" "$TMP_DIR/icon_1024.png"
sips -z 128 128 "$TMP_DIR/icon_1024.png" --out "$TMP_DIR/icon_128.png" >/dev/null
sips -z 256 256 "$TMP_DIR/icon_1024.png" --out "$TMP_DIR/icon_256.png" >/dev/null
sips -z 512 512 "$TMP_DIR/icon_1024.png" --out "$TMP_DIR/icon_512.png" >/dev/null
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
cp "$SCRIPT_DIR/save-reader-log.applescript" "$APP_PATH/Contents/Resources/save-reader-log.applescript"
cp "$TMP_DIR/applet.icns" "$APP_PATH/Contents/Resources/applet.icns"
rm -f "$APP_PATH/Contents/Resources/Assets.car"
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$APP_PATH/Contents/Info.plist" 2>/dev/null || true
codesign --force --deep --sign - "$APP_PATH"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP_PATH"
touch "$APP_PATH"

echo "Built: $APP_PATH"
