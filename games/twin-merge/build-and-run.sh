#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < twin-merge.bas | tr -d '\r' > clean.bas
petcat -w2 -o twin-merge.prg -- clean.bas
c1541 -format "twin-merge,01" d64 work.d64 -attach work.d64 -write twin-merge.prg "twin-merge"
x64sc -autostart "work.d64:twin-merge"
