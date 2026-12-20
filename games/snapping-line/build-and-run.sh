#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < snapping-line.bas | tr -d '\r' > clean.bas
petcat -w2 -o snapping-line.prg -- clean.bas
c1541 -format "snapping-line,01" d64 work.d64 -attach work.d64 -write snapping-line.prg "snapping-line"
x64sc -autostart "work.d64:snapping-line"
