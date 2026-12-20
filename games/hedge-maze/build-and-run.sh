#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < hedge-maze.bas | tr -d '\r' > clean.bas
petcat -w2 -o hedge-maze.prg -- clean.bas
c1541 -format "hedge-maze,01" d64 work.d64 -attach work.d64 -write hedge-maze.prg "hedge-maze"
x64sc -autostart "work.d64:hedge-maze"
