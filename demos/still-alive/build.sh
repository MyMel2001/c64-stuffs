#!/bin/sh
# Builds Still Alive from your copy of the QBASIC source.
# Usage: ./build.sh STILLALIVE.BAS
# Writes ../build/still-alive/still-alive.prg and .d64 (the same place demos/build.sh uses)
set -e
[ $# -eq 1 ] && [ -f "$1" ] || { echo "usage: ./build.sh STILLALIVE.BAS  (your QBASIC source file)" >&2; exit 2; }
src="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
CDPATH= cd -- "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
out=../build/still-alive
mkdir -p "$out"
python3 convert.py "$src" -o "$out/still-alive.prg"
rm -f "$out/still-alive.d64"
c1541 -format "still alive,01" d64 "$out/still-alive.d64" -attach "$out/still-alive.d64" -write "$out/still-alive.prg" "still-alive" >/dev/null
echo "built demos/build/still-alive/still-alive.d64"
