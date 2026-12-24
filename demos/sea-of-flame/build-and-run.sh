#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o sea-of-flame.prg sea-of-flame.s
c1541 -format "sea-of-flame,01" d64 work.d64 -attach work.d64 -write sea-of-flame.prg "sea-of-flame"
x64sc -autostart "work.d64:sea-of-flame"
