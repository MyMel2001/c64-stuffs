#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < planet-parade.bas | tr -d '\r' > clean.bas
petcat -w2 -o planet-parade.prg -- clean.bas
c1541 -format "planet-parade,01" d64 work.d64 -attach work.d64 -write planet-parade.prg "planet-parade"
x64sc -autostart "work.d64:planet-parade"
