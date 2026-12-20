#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < gap-glider.bas | tr -d '\r' > clean.bas
petcat -w2 -o gap-glider.prg -- clean.bas
c1541 -format "gap-glider,01" d64 work.d64 -attach work.d64 -write gap-glider.prg "gap-glider"
x64sc -autostart "work.d64:gap-glider"
