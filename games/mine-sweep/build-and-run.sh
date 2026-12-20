#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < mine-sweep.bas | tr -d '\r' > clean.bas
petcat -w2 -o mine-sweep.prg -- clean.bas
c1541 -format "mine-sweep,01" d64 work.d64 -attach work.d64 -write mine-sweep.prg "mine-sweep"
x64sc -autostart "work.d64:mine-sweep"
