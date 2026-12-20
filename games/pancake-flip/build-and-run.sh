#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pancake-flip.bas | tr -d '\r' > clean.bas
petcat -w2 -o pancake-flip.prg -- clean.bas
c1541 -format "pancake-flip,01" d64 work.d64 -attach work.d64 -write pancake-flip.prg "pancake-flip"
x64sc -autostart "work.d64:pancake-flip"
