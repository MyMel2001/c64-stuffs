#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < tile-cover.bas | tr -d '\r' > clean.bas
petcat -w2 -o tile-cover.prg -- clean.bas
c1541 -format "tile-cover,01" d64 work.d64 -attach work.d64 -write tile-cover.prg "tile-cover"
x64sc -autostart "work.d64:tile-cover"
