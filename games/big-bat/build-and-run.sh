#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o big-bat.prg big-bat.s
c1541 -format "big-bat,01" d64 work.d64 -attach work.d64 -write big-bat.prg "big-bat"
x64sc -autostart "work.d64:big-bat"
