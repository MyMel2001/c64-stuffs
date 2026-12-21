#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < dig-distance.bas | tr -d '\r' > clean.bas
petcat -w2 -o dig-distance.prg -- clean.bas
c1541 -format "dig-distance,01" d64 work.d64 -attach work.d64 -write dig-distance.prg "dig-distance"
x64sc -autostart "work.d64:dig-distance"
