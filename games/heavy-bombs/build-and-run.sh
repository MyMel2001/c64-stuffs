#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < heavy-bombs.bas | tr -d '\r' > clean.bas
petcat -w2 -o heavy-bombs.prg -- clean.bas
c1541 -format "heavy-bombs,01" d64 work.d64 -attach work.d64 -write heavy-bombs.prg "heavy-bombs"
x64sc -autostart "work.d64:heavy-bombs"
