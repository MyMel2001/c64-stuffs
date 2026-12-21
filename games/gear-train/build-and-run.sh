#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < gear-train.bas | tr -d '\r' > clean.bas
petcat -w2 -o gear-train.prg -- clean.bas
c1541 -format "gear-train,01" d64 work.d64 -attach work.d64 -write gear-train.prg "gear-train"
x64sc -autostart "work.d64:gear-train"
