#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < block-clock.bas | tr -d '\r' > clean.bas
petcat -w2 -o block-clock.prg -- clean.bas
c1541 -format "block-clock,01" d64 work.d64 -attach work.d64 -write block-clock.prg "block-clock"
x64sc -autostart "work.d64:block-clock"
