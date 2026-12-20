#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lost-number.bas | tr -d '\r' > clean.bas
petcat -w2 -o lost-number.prg -- clean.bas
c1541 -format "lost-number,01" d64 work.d64 -attach work.d64 -write lost-number.prg "lost-number"
x64sc -autostart "work.d64:lost-number"
