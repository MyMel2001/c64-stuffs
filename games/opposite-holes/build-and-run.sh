#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < opposite-holes.bas | tr -d '\r' > clean.bas
petcat -w2 -o opposite-holes.prg -- clean.bas
c1541 -format "opposite-holes,01" d64 work.d64 -attach work.d64 -write opposite-holes.prg "opposite-holes"
x64sc -autostart "work.d64:opposite-holes"
