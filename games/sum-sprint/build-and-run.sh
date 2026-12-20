#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sum-sprint.bas | tr -d '\r' > clean.bas
petcat -w2 -o sum-sprint.prg -- clean.bas
c1541 -format "sum-sprint,01" d64 work.d64 -attach work.d64 -write sum-sprint.prg "sum-sprint"
x64sc -autostart "work.d64:sum-sprint"
