#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < windy-links.bas | tr -d '\r' > clean.bas
petcat -w2 -o windy-links.prg -- clean.bas
c1541 -format "windy-links,01" d64 work.d64 -attach work.d64 -write windy-links.prg "windy-links"
x64sc -autostart "work.d64:windy-links"
