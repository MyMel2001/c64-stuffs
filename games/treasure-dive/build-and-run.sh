#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < treasure-dive.bas | tr -d '\r' > clean.bas
petcat -w2 -o treasure-dive.prg -- clean.bas
c1541 -format "treasure-dive,01" d64 work.d64 -attach work.d64 -write treasure-dive.prg "treasure-dive"
x64sc -autostart "work.d64:treasure-dive"
