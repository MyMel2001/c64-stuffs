#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < honest-scales.bas | tr -d '\r' > clean.bas
petcat -w2 -o honest-scales.prg -- clean.bas
c1541 -format "honest-scales,01" d64 work.d64 -attach work.d64 -write honest-scales.prg "honest-scales"
x64sc -autostart "work.d64:honest-scales"
