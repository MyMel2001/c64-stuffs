#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o wall-of-fire.prg wall-of-fire.s
c1541 -format "wall-of-fire,01" d64 work.d64 -attach work.d64 -write wall-of-fire.prg "wall-of-fire"
x64sc -autostart "work.d64:wall-of-fire"
