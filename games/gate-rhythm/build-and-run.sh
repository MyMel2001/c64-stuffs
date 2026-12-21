#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < gate-rhythm.bas | tr -d '\r' > clean.bas
petcat -w2 -o gate-rhythm.prg -- clean.bas
c1541 -format "gate-rhythm,01" d64 work.d64 -attach work.d64 -write gate-rhythm.prg "gate-rhythm"
x64sc -autostart "work.d64:gate-rhythm"
