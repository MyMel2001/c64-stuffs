#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o harbour-lights.prg harbour-lights.s
c1541 -format "harbour-lights,01" d64 work.d64 -attach work.d64 -write harbour-lights.prg "harbour-lights"
x64sc -autostart "work.d64:harbour-lights"
