#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < spinner-ring.bas | tr -d '\r' > clean.bas
petcat -w2 -o spinner-ring.prg -- clean.bas
c1541 -format "spinner-ring,01" d64 work.d64 -attach work.d64 -write spinner-ring.prg "spinner-ring"
x64sc -autostart "work.d64:spinner-ring"
