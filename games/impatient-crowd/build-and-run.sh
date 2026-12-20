#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < impatient-crowd.bas | tr -d '\r' > clean.bas
petcat -w2 -o impatient-crowd.prg -- clean.bas
c1541 -format "impatient-crowd,01" d64 work.d64 -attach work.d64 -write impatient-crowd.prg "impatient-crowd"
x64sc -autostart "work.d64:impatient-crowd"
