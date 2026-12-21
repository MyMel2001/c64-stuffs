#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < district-draw.bas | tr -d '\r' > clean.bas
petcat -w2 -o district-draw.prg -- clean.bas
c1541 -format "district-draw,01" d64 work.d64 -attach work.d64 -write district-draw.prg "district-draw"
x64sc -autostart "work.d64:district-draw"
