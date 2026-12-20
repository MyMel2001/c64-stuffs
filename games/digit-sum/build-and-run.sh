#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < digit-sum.bas | tr -d '\r' > clean.bas
petcat -w2 -o digit-sum.prg -- clean.bas
c1541 -format "digit-sum,01" d64 work.d64 -attach work.d64 -write digit-sum.prg "digit-sum"
x64sc -autostart "work.d64:digit-sum"
