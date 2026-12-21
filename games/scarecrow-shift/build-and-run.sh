#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < scarecrow-shift.bas | tr -d '\r' > clean.bas
petcat -w2 -o scarecrow-shift.prg -- clean.bas
c1541 -format "scarecrow-shift,01" d64 work.d64 -attach work.d64 -write scarecrow-shift.prg "scarecrow-shift"
x64sc -autostart "work.d64:scarecrow-shift"
