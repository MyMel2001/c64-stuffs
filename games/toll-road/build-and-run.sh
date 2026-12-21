#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < toll-road.bas | tr -d '\r' > clean.bas
petcat -w2 -o toll-road.prg -- clean.bas
c1541 -format "toll-road,01" d64 work.d64 -attach work.d64 -write toll-road.prg "toll-road"
x64sc -autostart "work.d64:toll-road"
