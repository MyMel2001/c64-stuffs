#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bat-cave-light.bas | tr -d '\r' > clean.bas
petcat -w2 -o bat-cave-light.prg -- clean.bas
c1541 -format "bat-cave-light,01" d64 work.d64 -attach work.d64 -write bat-cave-light.prg "bat-cave-light"
x64sc -autostart "work.d64:bat-cave-light"
