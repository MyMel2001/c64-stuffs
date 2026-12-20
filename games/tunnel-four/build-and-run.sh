#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < tunnel-four.bas | tr -d '\r' > clean.bas
petcat -w2 -o tunnel-four.prg -- clean.bas
c1541 -format "tunnel-four,01" d64 work.d64 -attach work.d64 -write tunnel-four.prg "tunnel-four"
x64sc -autostart "work.d64:tunnel-four"
