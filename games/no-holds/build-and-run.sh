#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < no-holds.bas | tr -d '\r' > clean.bas
petcat -w2 -o no-holds.prg -- clean.bas
c1541 -format "no-holds,01" d64 work.d64 -attach work.d64 -write no-holds.prg "no-holds"
x64sc -autostart "work.d64:no-holds"
