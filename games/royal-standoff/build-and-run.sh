#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < royal-standoff.bas | tr -d '\r' > clean.bas
petcat -w2 -o royal-standoff.prg -- clean.bas
c1541 -format "royal-standoff,01" d64 work.d64 -attach work.d64 -write royal-standoff.prg "royal-standoff"
x64sc -autostart "work.d64:royal-standoff"
