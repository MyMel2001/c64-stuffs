#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < reverse-recall.bas | tr -d '\r' > clean.bas
petcat -w2 -o reverse-recall.prg -- clean.bas
c1541 -format "reverse-recall,01" d64 work.d64 -attach work.d64 -write reverse-recall.prg "reverse-recall"
x64sc -autostart "work.d64:reverse-recall"
