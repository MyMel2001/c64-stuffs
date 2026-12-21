#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < queens-fill.bas | tr -d '\r' > clean.bas
petcat -w2 -o queens-fill.prg -- clean.bas
c1541 -format "queens-fill,01" d64 work.d64 -attach work.d64 -write queens-fill.prg "queens-fill"
x64sc -autostart "work.d64:queens-fill"
