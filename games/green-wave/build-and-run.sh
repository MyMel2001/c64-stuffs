#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < green-wave.bas | tr -d '\r' > clean.bas
petcat -w2 -o green-wave.prg -- clean.bas
c1541 -format "green-wave,01" d64 work.d64 -attach work.d64 -write green-wave.prg "green-wave"
x64sc -autostart "work.d64:green-wave"
