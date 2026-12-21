#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < frog-leap.bas | tr -d '\r' > clean.bas
petcat -w2 -o frog-leap.prg -- clean.bas
c1541 -format "frog-leap,01" d64 work.d64 -attach work.d64 -write frog-leap.prg "frog-leap"
x64sc -autostart "work.d64:frog-leap"
