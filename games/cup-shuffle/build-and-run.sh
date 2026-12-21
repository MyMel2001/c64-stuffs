#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < cup-shuffle.bas | tr -d '\r' > clean.bas
petcat -w2 -o cup-shuffle.prg -- clean.bas
c1541 -format "cup-shuffle,01" d64 work.d64 -attach work.d64 -write cup-shuffle.prg "cup-shuffle"
x64sc -autostart "work.d64:cup-shuffle"
