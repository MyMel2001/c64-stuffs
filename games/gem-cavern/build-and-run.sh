#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < gem-cavern.bas | tr -d '\r' > clean.bas
petcat -w2 -o gem-cavern.prg -- clean.bas
c1541 -format "gem-cavern,01" d64 work.d64 -attach work.d64 -write gem-cavern.prg "gem-cavern"
x64sc -autostart "work.d64:gem-cavern"
