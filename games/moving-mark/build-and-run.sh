#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < moving-mark.bas | tr -d '\r' > clean.bas
petcat -w2 -o moving-mark.prg -- clean.bas
c1541 -format "moving-mark,01" d64 work.d64 -attach work.d64 -write moving-mark.prg "moving-mark"
x64sc -autostart "work.d64:moving-mark"
