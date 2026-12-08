#!/bin/bash
set -euo pipefail
project="$(cd "$(dirname "$0")" && pwd)"
app="${1:-$project/build/截图转表格.app}"
mkdir -p "$app/Contents/MacOS"
cp "$project/src/Info.plist" "$app/Contents/Info.plist"
case "$(uname -m)" in
    arm64) target=arm64-apple-macos13 ;;
    x86_64) target=x86_64-apple-macos13 ;;
    *) echo "Unsupported Mac architecture" >&2; exit 1 ;;
esac
"$project/tools/swift-tool.sh" swiftc -target "$target" -enable-bare-slash-regex -whole-module-optimization -O \
    "$project/src/Table.swift" "$project/src/main.swift" \
    -o "$app/Contents/MacOS/ScreenshotToSheets"
xattr -r -d com.apple.FinderInfo "$app" 2>/dev/null || true
xattr -r -d com.apple.ResourceFork "$app" 2>/dev/null || true
codesign --force --sign - "$app"
codesign --verify --strict "$app"
