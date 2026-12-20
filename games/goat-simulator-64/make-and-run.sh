#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < goat.bas | tr -d '\r' > clean.bas
petcat -w2 -o goat.prg -- clean.bas
petcat -2 goat.prg
c1541 -format "goat,01" d64 work.d64 -attach work.d64 -write goat.prg goat
x64sc -autostart work.d64:goat
