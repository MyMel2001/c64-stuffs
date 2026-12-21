#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < beaver-dam.bas | tr -d '\r' > clean.bas
petcat -w2 -o beaver-dam.prg -- clean.bas
c1541 -format "beaver-dam,01" d64 work.d64 -attach work.d64 -write beaver-dam.prg "beaver-dam"
x64sc -autostart "work.d64:beaver-dam"
