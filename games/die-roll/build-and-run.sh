#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < die-roll.bas | tr -d '\r' > clean.bas
petcat -w2 -o die-roll.prg -- clean.bas
c1541 -format "die-roll,01" d64 work.d64 -attach work.d64 -write die-roll.prg "die-roll"
x64sc -autostart "work.d64:die-roll"
