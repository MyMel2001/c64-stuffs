#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < meteor-dodge.bas | tr -d '\r' > clean.bas
petcat -w2 -o meteor-dodge.prg -- clean.bas
c1541 -format "meteor-dodge,01" d64 work.d64 -attach work.d64 -write meteor-dodge.prg "meteor-dodge"
x64sc -autostart "work.d64:meteor-dodge"
