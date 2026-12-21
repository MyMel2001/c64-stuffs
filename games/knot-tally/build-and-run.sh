#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < knot-tally.bas | tr -d '\r' > clean.bas
petcat -w2 -o knot-tally.prg -- clean.bas
c1541 -format "knot-tally,01" d64 work.d64 -attach work.d64 -write knot-tally.prg "knot-tally"
x64sc -autostart "work.d64:knot-tally"
