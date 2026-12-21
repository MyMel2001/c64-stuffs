#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < wind-layers.bas | tr -d '\r' > clean.bas
petcat -w2 -o wind-layers.prg -- clean.bas
c1541 -format "wind-layers,01" d64 work.d64 -attach work.d64 -write wind-layers.prg "wind-layers"
x64sc -autostart "work.d64:wind-layers"
