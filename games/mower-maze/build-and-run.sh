#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < mower-maze.bas | tr -d '\r' > clean.bas
petcat -w2 -o mower-maze.prg -- clean.bas
c1541 -format "mower-maze,01" d64 work.d64 -attach work.d64 -write mower-maze.prg "mower-maze"
x64sc -autostart "work.d64:mower-maze"
