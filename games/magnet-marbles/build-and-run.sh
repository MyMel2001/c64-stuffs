#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < magnet-marbles.bas | tr -d '\r' > clean.bas
petcat -w2 -o magnet-marbles.prg -- clean.bas
c1541 -format "magnet-marbles,01" d64 work.d64 -attach work.d64 -write magnet-marbles.prg "magnet-marbles"
x64sc -autostart "work.d64:magnet-marbles"
