#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pyramid-sums.bas | tr -d '\r' > clean.bas
petcat -w2 -o pyramid-sums.prg -- clean.bas
c1541 -format "pyramid-sums,01" d64 work.d64 -attach work.d64 -write pyramid-sums.prg "pyramid-sums"
x64sc -autostart "work.d64:pyramid-sums"
