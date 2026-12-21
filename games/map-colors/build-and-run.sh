#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < map-colors.bas | tr -d '\r' > clean.bas
petcat -w2 -o map-colors.prg -- clean.bas
c1541 -format "map-colors,01" d64 work.d64 -attach work.d64 -write map-colors.prg "map-colors"
x64sc -autostart "work.d64:map-colors"
