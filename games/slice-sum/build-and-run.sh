#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < slice-sum.bas | tr -d '\r' > clean.bas
petcat -w2 -o slice-sum.prg -- clean.bas
c1541 -format "slice-sum,01" d64 work.d64 -attach work.d64 -write slice-sum.prg "slice-sum"
x64sc -autostart "work.d64:slice-sum"
