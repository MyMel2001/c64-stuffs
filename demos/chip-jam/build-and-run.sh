#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < chip-jam.bas | tr -d '\r' > clean.bas
petcat -w2 -o chip-jam.prg -- clean.bas
c1541 -format "chip-jam,01" d64 work.d64 -attach work.d64 -write chip-jam.prg "chip-jam"
x64sc -autostart "work.d64:chip-jam"
