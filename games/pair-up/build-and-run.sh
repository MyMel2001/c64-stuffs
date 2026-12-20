#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pair-up.bas | tr -d '\r' > clean.bas
petcat -w2 -o pair-up.prg -- clean.bas
c1541 -format "pair-up,01" d64 work.d64 -attach work.d64 -write pair-up.prg "pair-up"
x64sc -autostart "work.d64:pair-up"
