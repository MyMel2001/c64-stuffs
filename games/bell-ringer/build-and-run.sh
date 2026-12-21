#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bell-ringer.bas | tr -d '\r' > clean.bas
petcat -w2 -o bell-ringer.prg -- clean.bas
c1541 -format "bell-ringer,01" d64 work.d64 -attach work.d64 -write bell-ringer.prg "bell-ringer"
x64sc -autostart "work.d64:bell-ringer"
