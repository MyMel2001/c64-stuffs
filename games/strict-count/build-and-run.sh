#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < strict-count.bas | tr -d '\r' > clean.bas
petcat -w2 -o strict-count.prg -- clean.bas
c1541 -format "strict-count,01" d64 work.d64 -attach work.d64 -write strict-count.prg "strict-count"
x64sc -autostart "work.d64:strict-count"
