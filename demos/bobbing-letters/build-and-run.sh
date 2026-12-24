#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o bobbing-letters.prg bobbing-letters.s
c1541 -format "bobbing-letters,01" d64 work.d64 -attach work.d64 -write bobbing-letters.prg "bobbing-letters"
x64sc -autostart "work.d64:bobbing-letters"
