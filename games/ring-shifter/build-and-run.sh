#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ring-shifter.bas | tr -d '\r' > clean.bas
petcat -w2 -o ring-shifter.prg -- clean.bas
c1541 -format "ring-shifter,01" d64 work.d64 -attach work.d64 -write ring-shifter.prg "ring-shifter"
x64sc -autostart "work.d64:ring-shifter"
