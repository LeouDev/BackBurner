#!/bin/zsh
set -euo pipefail
ROOT="${0:A:h}"
xcodebuild -project "$ROOT/LeouMouseFix.xcodeproj" -scheme "Leou Mouse Fix" -configuration Release -derivedDataPath "$ROOT/.build" build
APP="$ROOT/.build/Build/Products/Release/Leou Mouse Fix.app"
OUT="$ROOT/Leou Mouse Fix.app"
rm -rf "$OUT"
ditto "$APP" "$OUT"
codesign --force --deep --sign - "$OUT"
echo "Built: $OUT"
