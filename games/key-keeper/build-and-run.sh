#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < key-keeper.bas | tr -d '\r' > clean.bas
petcat -w2 -o key-keeper.prg -- clean.bas
c1541 -format "key-keeper,01" d64 work.d64 -attach work.d64 -write key-keeper.prg "key-keeper"
x64sc -autostart "work.d64:key-keeper"
