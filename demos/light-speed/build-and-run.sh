#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o light-speed.prg light-speed.s
c1541 -format "light-speed,01" d64 work.d64 -attach work.d64 -write light-speed.prg "light-speed"
x64sc -autostart "work.d64:light-speed"
