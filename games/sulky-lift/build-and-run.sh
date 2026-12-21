#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sulky-lift.bas | tr -d '\r' > clean.bas
petcat -w2 -o sulky-lift.prg -- clean.bas
c1541 -format "sulky-lift,01" d64 work.d64 -attach work.d64 -write sulky-lift.prg "sulky-lift"
x64sc -autostart "work.d64:sulky-lift"
