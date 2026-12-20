#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < vanishing-marks.bas | tr -d '\r' > clean.bas
petcat -w2 -o vanishing-marks.prg -- clean.bas
c1541 -format "vanishing-marks,01" d64 work.d64 -attach work.d64 -write vanishing-marks.prg "vanishing-marks"
x64sc -autostart "work.d64:vanishing-marks"
