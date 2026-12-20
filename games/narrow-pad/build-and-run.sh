#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < narrow-pad.bas | tr -d '\r' > clean.bas
petcat -w2 -o narrow-pad.prg -- clean.bas
c1541 -format "narrow-pad,01" d64 work.d64 -attach work.d64 -write narrow-pad.prg "narrow-pad"
x64sc -autostart "work.d64:narrow-pad"
