#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < limited-water.bas | tr -d '\r' > clean.bas
petcat -w2 -o limited-water.prg -- clean.bas
c1541 -format "limited-water,01" d64 work.d64 -attach work.d64 -write limited-water.prg "limited-water"
x64sc -autostart "work.d64:limited-water"
