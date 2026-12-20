#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < water-jugs.bas | tr -d '\r' > clean.bas
petcat -w2 -o water-jugs.prg -- clean.bas
c1541 -format "water-jugs,01" d64 work.d64 -attach work.d64 -write water-jugs.prg "water-jugs"
x64sc -autostart "work.d64:water-jugs"
