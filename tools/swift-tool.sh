#!/bin/bash
set -euo pipefail

tool="$1"
shift
root="$(cd "$(dirname "$0")/.." && pwd)"
developer="$(xcode-select -p)"
include="$developer/usr/include/swift"
overlay="${SCREENSHOT_SWIFT_VFS_OVERLAY:-}"

# Some Command Line Tools upgrades leave the old Clang module map installed.
# Mask it for these commands without changing the selected toolchain on disk.
if [[ -z "$overlay" && "$developer" == "/Library/Developer/CommandLineTools" ]] &&
   [[ -f "$include/bridging.modulemap" && -f "$include/module.modulemap" ]] &&
   grep -q '^module SwiftBridging ' "$include/bridging.modulemap" &&
   grep -q '^module SwiftBridging ' "$include/module.modulemap"; then
    mkdir -p "$root/build/compiler-fix"
    overlay="$root/build/compiler-fix/overlay.json"
    python3 - "$overlay" "$include/module.modulemap" <<'PY'
from pathlib import Path
import json
import sys

overlay = Path(sys.argv[1])
empty = overlay.with_name("empty.modulemap")
empty.write_text("// Superseded by bridging.modulemap.\n")
data = {"version": 0, "roots": [{"type": "file", "name": sys.argv[2],
                                    "external-contents": str(empty)}]}
overlay.write_text(json.dumps(data))
PY
fi

if [[ -n "$overlay" ]]; then
    set -- -vfsoverlay "$overlay" -Xcc -ivfsoverlay -Xcc "$overlay" "$@"
fi
exec "$tool" "$@"
