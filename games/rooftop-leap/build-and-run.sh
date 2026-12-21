#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < rooftop-leap.bas | tr -d '\r' > clean.bas
petcat -w2 -o rooftop-leap.prg -- clean.bas
c1541 -format "rooftop-leap,01" d64 work.d64 -attach work.d64 -write rooftop-leap.prg "rooftop-leap"
x64sc -autostart "work.d64:rooftop-leap"
