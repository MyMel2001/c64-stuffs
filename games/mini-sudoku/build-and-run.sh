#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < mini-sudoku.bas | tr -d '\r' > clean.bas
petcat -w2 -o mini-sudoku.prg -- clean.bas
c1541 -format "mini-sudoku,01" d64 work.d64 -attach work.d64 -write mini-sudoku.prg "mini-sudoku"
x64sc -autostart "work.d64:mini-sudoku"
