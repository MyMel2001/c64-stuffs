#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < flash-memory.bas | tr -d '\r' > clean.bas
petcat -w2 -o flash-memory.prg -- clean.bas
c1541 -format "flash-memory,01" d64 work.d64 -attach work.d64 -write flash-memory.prg "flash-memory"
x64sc -autostart "work.d64:flash-memory"
