#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < burnt-sides.bas | tr -d '\r' > clean.bas
petcat -w2 -o burnt-sides.prg -- clean.bas
c1541 -format "burnt-sides,01" d64 work.d64 -attach work.d64 -write burnt-sides.prg "burnt-sides"
x64sc -autostart "work.d64:burnt-sides"
