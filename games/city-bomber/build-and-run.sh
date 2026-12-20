#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < city-bomber.bas | tr -d '\r' > clean.bas
petcat -w2 -o city-bomber.prg -- clean.bas
c1541 -format "city-bomber,01" d64 work.d64 -attach work.d64 -write city-bomber.prg "city-bomber"
x64sc -autostart "work.d64:city-bomber"
