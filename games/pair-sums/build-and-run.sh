#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pair-sums.bas | tr -d '\r' > clean.bas
petcat -w2 -o pair-sums.prg -- clean.bas
c1541 -format "pair-sums,01" d64 work.d64 -attach work.d64 -write pair-sums.prg "pair-sums"
x64sc -autostart "work.d64:pair-sums"
