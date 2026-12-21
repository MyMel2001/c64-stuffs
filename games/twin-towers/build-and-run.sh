#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < twin-towers.bas | tr -d '\r' > clean.bas
petcat -w2 -o twin-towers.prg -- clean.bas
c1541 -format "twin-towers,01" d64 work.d64 -attach work.d64 -write twin-towers.prg "twin-towers"
x64sc -autostart "work.d64:twin-towers"
