#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < crate-rush.bas | tr -d '\r' > clean.bas
petcat -w2 -o crate-rush.prg -- clean.bas
c1541 -format "crate-rush,01" d64 work.d64 -attach work.d64 -write crate-rush.prg "crate-rush"
x64sc -autostart "work.d64:crate-rush"
