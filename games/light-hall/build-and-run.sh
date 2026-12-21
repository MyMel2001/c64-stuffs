#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < light-hall.bas | tr -d '\r' > clean.bas
petcat -w2 -o light-hall.prg -- clean.bas
c1541 -format "light-hall,01" d64 work.d64 -attach work.d64 -write light-hall.prg "light-hall"
x64sc -autostart "work.d64:light-hall"
