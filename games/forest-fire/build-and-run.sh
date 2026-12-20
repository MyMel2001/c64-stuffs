#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < forest-fire.bas | tr -d '\r' > clean.bas
petcat -w2 -o forest-fire.prg -- clean.bas
c1541 -format "forest-fire,01" d64 work.d64 -attach work.d64 -write forest-fire.prg "forest-fire"
x64sc -autostart "work.d64:forest-fire"
