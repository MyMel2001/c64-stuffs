#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lying-oracle.bas | tr -d '\r' > clean.bas
petcat -w2 -o lying-oracle.prg -- clean.bas
c1541 -format "lying-oracle,01" d64 work.d64 -attach work.d64 -write lying-oracle.prg "lying-oracle"
x64sc -autostart "work.d64:lying-oracle"
