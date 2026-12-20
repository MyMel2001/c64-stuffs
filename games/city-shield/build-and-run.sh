#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < city-shield.bas | tr -d '\r' > clean.bas
petcat -w2 -o city-shield.prg -- clean.bas
c1541 -format "city-shield,01" d64 work.d64 -attach work.d64 -write city-shield.prg "city-shield"
x64sc -autostart "work.d64:city-shield"
