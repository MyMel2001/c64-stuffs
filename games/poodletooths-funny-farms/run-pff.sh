#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < farms.bas | tr -d '\r' > clean.bas
petcat -w2 -o farms.prg -- clean.bas
petcat -2 farms.prg
c1541 -format "farms,01" d64 work.d64 -attach work.d64 -write farms.prg farms
x64sc -autostart work.d64:farms
