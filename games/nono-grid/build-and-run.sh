#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < nono-grid.bas | tr -d '\r' > clean.bas
petcat -w2 -o nono-grid.prg -- clean.bas
c1541 -format "nono-grid,01" d64 work.d64 -attach work.d64 -write nono-grid.prg "nono-grid"
x64sc -autostart "work.d64:nono-grid"
