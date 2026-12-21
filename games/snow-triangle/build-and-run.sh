#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < snow-triangle.bas | tr -d '\r' > clean.bas
petcat -w2 -o snow-triangle.prg -- clean.bas
c1541 -format "snow-triangle,01" d64 work.d64 -attach work.d64 -write snow-triangle.prg "snow-triangle"
x64sc -autostart "work.d64:snow-triangle"
