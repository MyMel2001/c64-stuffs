#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < armoured-raiders.bas | tr -d '\r' > clean.bas
petcat -w2 -o armoured-raiders.prg -- clean.bas
c1541 -format "armoured-raiders,01" d64 work.d64 -attach work.d64 -write armoured-raiders.prg "armoured-raiders"
x64sc -autostart "work.d64:armoured-raiders"
