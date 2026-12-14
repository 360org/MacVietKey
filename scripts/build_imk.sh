#!/bin/bash
# Build MacVietKeyIM.app (InputMethodKit front-end) and embed it into MacVietKey.app.
# Usage: scripts/build_imk.sh <path/to/MacVietKey.app> <marketing_version> <build_number>
set -euo pipefail
APP="$1"; VER="$2"; BUILD="$3"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/Sources/MacVietKey/macOS/MacVietKeyIM"
RES="$ROOT/Sources/MacVietKey/macOS/ModernKey/Resources"
IMK="$APP/Contents/Library/InputMethods/MacVietKeyIM.app"

rm -rf "$IMK"
mkdir -p "$IMK/Contents/MacOS" "$IMK/Contents/Resources"
clang++ -std=c++14 -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -O2 -fobjc-arc \
  -Wno-deprecated-declarations -I "$ROOT/Sources/MacVietKey/engine" \
  "$SRC/main.mm" "$ROOT"/Sources/MacVietKey/engine/*.cpp \
  -framework Cocoa -framework InputMethodKit -framework Carbon \
  -o "$IMK/Contents/MacOS/MacVietKeyIM"
sed -e "s/\$(MARKETING_VERSION)/$VER/" -e "s/\$(CURRENT_PROJECT_VERSION)/$BUILD/" \
  "$SRC/Info.plist" > "$IMK/Contents/Info.plist"
printf "APPL????" > "$IMK/Contents/PkgInfo"
tiffutil -cathidpicheck "$RES/Status.png" "$RES/Status@2x.png" -out "$IMK/Contents/Resources/MacVietKeyIM.tiff" >/dev/null
codesign --force --sign - -i com.vuahethong.inputmethod.MacVietKey \
  -r='designated => identifier "com.vuahethong.inputmethod.MacVietKey"' "$IMK"
echo "Embedded $IMK"
