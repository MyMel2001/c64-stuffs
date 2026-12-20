#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ten-pins.bas | tr -d '\r' > clean.bas
petcat -w2 -o ten-pins.prg -- clean.bas
c1541 -format "ten-pins,01" d64 work.d64 -attach work.d64 -write ten-pins.prg "ten-pins"
x64sc -autostart "work.d64:ten-pins"
