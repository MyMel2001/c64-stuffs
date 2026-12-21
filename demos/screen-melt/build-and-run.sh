#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < screen-melt.bas | tr -d '\r' > clean.bas
petcat -w2 -o screen-melt.prg -- clean.bas
c1541 -format "screen-melt,01" d64 work.d64 -attach work.d64 -write screen-melt.prg "screen-melt"
x64sc -autostart "work.d64:screen-melt"
