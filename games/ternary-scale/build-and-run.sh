#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ternary-scale.bas | tr -d '\r' > clean.bas
petcat -w2 -o ternary-scale.prg -- clean.bas
c1541 -format "ternary-scale,01" d64 work.d64 -attach work.d64 -write ternary-scale.prg "ternary-scale"
x64sc -autostart "work.d64:ternary-scale"
