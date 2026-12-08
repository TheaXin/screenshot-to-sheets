#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
app="${1:-$root/build/截图转表格.app}"
tmp="$(mktemp -d)"
trap 'rm -r "$tmp"' EXIT
"$root/tools/swift-tool.sh" swift "$root/tests/MakeFixture.swift" "$tmp/sample.png"
"$app/Contents/MacOS/ScreenshotToSheets" --recognize "$tmp/sample.png" > "$tmp/actual.tsv"
printf '品項\tQuantity\tAmount\n凍檸茶\t12\t38.50\n燕麥奶\t\t24.00\nSparkling Water\t3\t19.20\n' > "$tmp/expected.tsv"
diff -u "$tmp/expected.tsv" "$tmp/actual.tsv"
printf '通过：中英混排、三列、空单元格和小数。\n'
