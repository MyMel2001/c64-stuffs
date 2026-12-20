#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < small-lift.bas | tr -d '\r' > clean.bas
petcat -w2 -o small-lift.prg -- clean.bas
c1541 -format "small-lift,01" d64 work.d64 -attach work.d64 -write small-lift.prg "small-lift"
x64sc -autostart "work.d64:small-lift"
