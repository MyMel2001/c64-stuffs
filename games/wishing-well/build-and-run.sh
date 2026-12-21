#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < wishing-well.bas | tr -d '\r' > clean.bas
petcat -w2 -o wishing-well.prg -- clean.bas
c1541 -format "wishing-well,01" d64 work.d64 -attach work.d64 -write wishing-well.prg "wishing-well"
x64sc -autostart "work.d64:wishing-well"
