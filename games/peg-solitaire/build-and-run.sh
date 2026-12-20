#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < peg-solitaire.bas | tr -d '\r' > clean.bas
petcat -w2 -o peg-solitaire.prg -- clean.bas
c1541 -format "peg-solitaire,01" d64 work.d64 -attach work.d64 -write peg-solitaire.prg "peg-solitaire"
x64sc -autostart "work.d64:peg-solitaire"
