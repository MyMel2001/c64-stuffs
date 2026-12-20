#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < next-in-line.bas | tr -d '\r' > clean.bas
petcat -w2 -o next-in-line.prg -- clean.bas
c1541 -format "next-in-line,01" d64 work.d64 -attach work.d64 -write next-in-line.prg "next-in-line"
x64sc -autostart "work.d64:next-in-line"
