#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < vector-balls.bas | tr -d '\r' > clean.bas
petcat -w2 -o vector-balls.prg -- clean.bas
c1541 -format "vector-balls,01" d64 work.d64 -attach work.d64 -write vector-balls.prg "vector-balls"
x64sc -autostart "work.d64:vector-balls"
