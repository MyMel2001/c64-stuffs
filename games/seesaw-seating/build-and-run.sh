#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < seesaw-seating.bas | tr -d '\r' > clean.bas
petcat -w2 -o seesaw-seating.prg -- clean.bas
c1541 -format "seesaw-seating,01" d64 work.d64 -attach work.d64 -write seesaw-seating.prg "seesaw-seating"
x64sc -autostart "work.d64:seesaw-seating"
