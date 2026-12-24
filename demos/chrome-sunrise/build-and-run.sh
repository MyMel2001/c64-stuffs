#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o chrome-sunrise.prg chrome-sunrise.s
c1541 -format "chrome-sunrise,01" d64 work.d64 -attach work.d64 -write chrome-sunrise.prg "chrome-sunrise"
x64sc -autostart "work.d64:chrome-sunrise"
