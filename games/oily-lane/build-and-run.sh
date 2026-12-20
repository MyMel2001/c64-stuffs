#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < oily-lane.bas | tr -d '\r' > clean.bas
petcat -w2 -o oily-lane.prg -- clean.bas
c1541 -format "oily-lane,01" d64 work.d64 -attach work.d64 -write oily-lane.prg "oily-lane"
x64sc -autostart "work.d64:oily-lane"
