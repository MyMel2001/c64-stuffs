#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < blocked-board.bas | tr -d '\r' > clean.bas
petcat -w2 -o blocked-board.prg -- clean.bas
c1541 -format "blocked-board,01" d64 work.d64 -attach work.d64 -write blocked-board.prg "blocked-board"
x64sc -autostart "work.d64:blocked-board"
