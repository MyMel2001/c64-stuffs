#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ferry-weights.bas | tr -d '\r' > clean.bas
petcat -w2 -o ferry-weights.prg -- clean.bas
c1541 -format "ferry-weights,01" d64 work.d64 -attach work.d64 -write ferry-weights.prg "ferry-weights"
x64sc -autostart "work.d64:ferry-weights"
