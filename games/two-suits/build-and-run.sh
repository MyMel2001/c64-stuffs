#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < two-suits.bas | tr -d '\r' > clean.bas
petcat -w2 -o two-suits.prg -- clean.bas
c1541 -format "two-suits,01" d64 work.d64 -attach work.d64 -write two-suits.prg "two-suits"
x64sc -autostart "work.d64:two-suits"
