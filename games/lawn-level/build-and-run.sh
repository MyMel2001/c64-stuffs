#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lawn-level.bas | tr -d '\r' > clean.bas
petcat -w2 -o lawn-level.prg -- clean.bas
c1541 -format "lawn-level,01" d64 work.d64 -attach work.d64 -write lawn-level.prg "lawn-level"
x64sc -autostart "work.d64:lawn-level"
