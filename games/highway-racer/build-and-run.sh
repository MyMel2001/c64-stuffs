#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < highway-racer.bas | tr -d '\r' > clean.bas
petcat -w2 -o highway-racer.prg -- clean.bas
c1541 -format "highway-racer,01" d64 work.d64 -attach work.d64 -write highway-racer.prg "highway-racer"
x64sc -autostart "work.d64:highway-racer"
