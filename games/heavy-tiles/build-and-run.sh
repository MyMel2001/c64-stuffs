#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < heavy-tiles.bas | tr -d '\r' > clean.bas
petcat -w2 -o heavy-tiles.prg -- clean.bas
c1541 -format "heavy-tiles,01" d64 work.d64 -attach work.d64 -write heavy-tiles.prg "heavy-tiles"
x64sc -autostart "work.d64:heavy-tiles"
