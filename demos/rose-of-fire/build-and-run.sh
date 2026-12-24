#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o rose-of-fire.prg rose-of-fire.s
c1541 -format "rose-of-fire,01" d64 work.d64 -attach work.d64 -write rose-of-fire.prg "rose-of-fire"
x64sc -autostart "work.d64:rose-of-fire"
