#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < tank-duel.bas | tr -d '\r' > clean.bas
petcat -w2 -o tank-duel.prg -- clean.bas
c1541 -format "tank-duel,01" d64 work.d64 -attach work.d64 -write tank-duel.prg "tank-duel"
x64sc -autostart "work.d64:tank-duel"
