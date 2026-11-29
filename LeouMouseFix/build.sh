#!/bin/zsh
set -euo pipefail
ROOT="${0:A:h}"
OUT="$ROOT/Leou Mouse Fix.app"
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
swiftc -module-cache-path "$ROOT/.modulecache" "$ROOT/Sources/main.swift" -o "$OUT/Contents/MacOS/LeouMouseFix" -framework AppKit -framework ApplicationServices -framework CoreGraphics -O
printf 'APPL????' > "$OUT/Contents/PkgInfo"
cat > "$OUT/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleExecutable</key><string>LeouMouseFix</string>
<key>CFBundleIdentifier</key><string>com.leou.mousefix</string>
<key>CFBundleName</key><string>Leou Mouse Fix</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$OUT"
echo "Built: $OUT"
