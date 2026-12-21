#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < money-loop.bas | tr -d '\r' > clean.bas
petcat -w2 -o money-loop.prg -- clean.bas
c1541 -format "money-loop,01" d64 work.d64 -attach work.d64 -write money-loop.prg "money-loop"
x64sc -autostart "work.d64:money-loop"
