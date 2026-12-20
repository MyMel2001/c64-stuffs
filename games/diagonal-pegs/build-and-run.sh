#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < diagonal-pegs.bas | tr -d '\r' > clean.bas
petcat -w2 -o diagonal-pegs.prg -- clean.bas
c1541 -format "diagonal-pegs,01" d64 work.d64 -attach work.d64 -write diagonal-pegs.prg "diagonal-pegs"
x64sc -autostart "work.d64:diagonal-pegs"
