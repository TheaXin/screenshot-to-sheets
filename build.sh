#!/bin/bash
set -euo pipefail
project="$(cd "$(dirname "$0")" && pwd)"
app="${1:-$project/build/截图转表格.app}"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$project/src/Info.plist" "$app/Contents/Info.plist"

icon_work="$(mktemp -d)"
trap 'rm -rf -- "$icon_work"' EXIT
iconset="$icon_work/AppIcon.iconset"
logo="$project/assets/logo.png"
mkdir "$iconset"
for size in 16 32 128 256 512; do
    retina_size=$((size * 2))
    /usr/bin/sips -z "$size" "$size" "$logo" \
        --out "$iconset/icon_${size}x${size}.png" >/dev/null
    /usr/bin/sips -z "$retina_size" "$retina_size" "$logo" \
        --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done
/usr/bin/iconutil -c icns "$iconset" -o "$app/Contents/Resources/AppIcon.icns"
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
