#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < necklace-snip.bas | tr -d '\r' > clean.bas
petcat -w2 -o necklace-snip.prg -- clean.bas
c1541 -format "necklace-snip,01" d64 work.d64 -attach work.d64 -write necklace-snip.prg "necklace-snip"
x64sc -autostart "work.d64:necklace-snip"
