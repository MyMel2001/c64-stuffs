#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < swapped-labels.bas | tr -d '\r' > clean.bas
petcat -w2 -o swapped-labels.prg -- clean.bas
c1541 -format "swapped-labels,01" d64 work.d64 -attach work.d64 -write swapped-labels.prg "swapped-labels"
x64sc -autostart "work.d64:swapped-labels"
