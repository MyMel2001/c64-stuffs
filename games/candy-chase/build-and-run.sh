#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < candy-chase.bas | tr -d '\r' > clean.bas
petcat -w2 -o candy-chase.prg -- clean.bas
c1541 -format "candy-chase,01" d64 work.d64 -attach work.d64 -write candy-chase.prg "candy-chase"
x64sc -autostart "work.d64:candy-chase"
