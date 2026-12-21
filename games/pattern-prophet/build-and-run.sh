#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pattern-prophet.bas | tr -d '\r' > clean.bas
petcat -w2 -o pattern-prophet.prg -- clean.bas
c1541 -format "pattern-prophet,01" d64 work.d64 -attach work.d64 -write pattern-prophet.prg "pattern-prophet"
x64sc -autostart "work.d64:pattern-prophet"
