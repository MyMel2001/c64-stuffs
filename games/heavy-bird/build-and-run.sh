#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < heavy-bird.bas | tr -d '\r' > clean.bas
petcat -w2 -o heavy-bird.prg -- clean.bas
c1541 -format "heavy-bird,01" d64 work.d64 -attach work.d64 -write heavy-bird.prg "heavy-bird"
x64sc -autostart "work.d64:heavy-bird"
