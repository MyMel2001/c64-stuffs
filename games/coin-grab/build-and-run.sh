#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < coin-grab.bas | tr -d '\r' > clean.bas
petcat -w2 -o coin-grab.prg -- clean.bas
c1541 -format "coin-grab,01" d64 work.d64 -attach work.d64 -write coin-grab.prg "coin-grab"
x64sc -autostart "work.d64:coin-grab"
