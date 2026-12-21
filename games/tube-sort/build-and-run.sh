#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < tube-sort.bas | tr -d '\r' > clean.bas
petcat -w2 -o tube-sort.prg -- clean.bas
c1541 -format "tube-sort,01" d64 work.d64 -attach work.d64 -write tube-sort.prg "tube-sort"
x64sc -autostart "work.d64:tube-sort"
