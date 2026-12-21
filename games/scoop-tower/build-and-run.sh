#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < scoop-tower.bas | tr -d '\r' > clean.bas
petcat -w2 -o scoop-tower.prg -- clean.bas
c1541 -format "scoop-tower,01" d64 work.d64 -attach work.d64 -write scoop-tower.prg "scoop-tower"
x64sc -autostart "work.d64:scoop-tower"
