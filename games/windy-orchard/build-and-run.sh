#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < windy-orchard.bas | tr -d '\r' > clean.bas
petcat -w2 -o windy-orchard.prg -- clean.bas
c1541 -format "windy-orchard,01" d64 work.d64 -attach work.d64 -write windy-orchard.prg "windy-orchard"
x64sc -autostart "work.d64:windy-orchard"
