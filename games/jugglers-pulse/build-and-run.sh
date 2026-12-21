#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < jugglers-pulse.bas | tr -d '\r' > clean.bas
petcat -w2 -o jugglers-pulse.prg -- clean.bas
c1541 -format "jugglers-pulse,01" d64 work.d64 -attach work.d64 -write jugglers-pulse.prg "jugglers-pulse"
x64sc -autostart "work.d64:jugglers-pulse"
