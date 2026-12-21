#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ifs-fern.bas | tr -d '\r' > clean.bas
petcat -w2 -o ifs-fern.prg -- clean.bas
c1541 -format "ifs-fern,01" d64 work.d64 -attach work.d64 -write ifs-fern.prg "ifs-fern"
x64sc -autostart "work.d64:ifs-fern"
