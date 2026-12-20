#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < loaded-dice.bas | tr -d '\r' > clean.bas
petcat -w2 -o loaded-dice.prg -- clean.bas
c1541 -format "loaded-dice,01" d64 work.d64 -attach work.d64 -write loaded-dice.prg "loaded-dice"
x64sc -autostart "work.d64:loaded-dice"
