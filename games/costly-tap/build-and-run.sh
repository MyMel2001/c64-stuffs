#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < costly-tap.bas | tr -d '\r' > clean.bas
petcat -w2 -o costly-tap.prg -- clean.bas
c1541 -format "costly-tap,01" d64 work.d64 -attach work.d64 -write costly-tap.prg "costly-tap"
x64sc -autostart "work.d64:costly-tap"
