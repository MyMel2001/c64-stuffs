#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < rook-and-bishop.bas | tr -d '\r' > clean.bas
petcat -w2 -o rook-and-bishop.prg -- clean.bas
c1541 -format "rook-and-bishop,01" d64 work.d64 -attach work.d64 -write rook-and-bishop.prg "rook-and-bishop"
x64sc -autostart "work.d64:rook-and-bishop"
