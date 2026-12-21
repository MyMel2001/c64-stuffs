#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < suitcase-squeeze.bas | tr -d '\r' > clean.bas
petcat -w2 -o suitcase-squeeze.prg -- clean.bas
c1541 -format "suitcase-squeeze,01" d64 work.d64 -attach work.d64 -write suitcase-squeeze.prg "suitcase-squeeze"
x64sc -autostart "work.d64:suitcase-squeeze"
