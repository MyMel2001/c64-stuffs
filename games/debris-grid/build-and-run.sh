#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < debris-grid.bas | tr -d '\r' > clean.bas
petcat -w2 -o debris-grid.prg -- clean.bas
c1541 -format "debris-grid,01" d64 work.d64 -attach work.d64 -write debris-grid.prg "debris-grid"
x64sc -autostart "work.d64:debris-grid"
