#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < cave-copter.bas | tr -d '\r' > clean.bas
petcat -w2 -o cave-copter.prg -- clean.bas
c1541 -format "cave-copter,01" d64 work.d64 -attach work.d64 -write cave-copter.prg "cave-copter"
x64sc -autostart "work.d64:cave-copter"
