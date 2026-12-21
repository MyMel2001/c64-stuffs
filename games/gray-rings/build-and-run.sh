#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < gray-rings.bas | tr -d '\r' > clean.bas
petcat -w2 -o gray-rings.prg -- clean.bas
c1541 -format "gray-rings,01" d64 work.d64 -attach work.d64 -write gray-rings.prg "gray-rings"
x64sc -autostart "work.d64:gray-rings"
