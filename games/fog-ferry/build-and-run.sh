#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < fog-ferry.bas | tr -d '\r' > clean.bas
petcat -w2 -o fog-ferry.prg -- clean.bas
c1541 -format "fog-ferry,01" d64 work.d64 -attach work.d64 -write fog-ferry.prg "fog-ferry"
x64sc -autostart "work.d64:fog-ferry"
