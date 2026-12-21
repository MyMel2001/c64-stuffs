#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bridge-return.bas | tr -d '\r' > clean.bas
petcat -w2 -o bridge-return.prg -- clean.bas
c1541 -format "bridge-return,01" d64 work.d64 -attach work.d64 -write bridge-return.prg "bridge-return"
x64sc -autostart "work.d64:bridge-return"
