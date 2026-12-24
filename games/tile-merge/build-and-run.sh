#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o tile-merge.prg tile-merge.s
c1541 -format "tile-merge,01" d64 work.d64 -attach work.d64 -write tile-merge.prg "tile-merge"
x64sc -autostart "work.d64:tile-merge"
