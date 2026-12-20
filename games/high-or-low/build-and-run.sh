#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < high-or-low.bas | tr -d '\r' > clean.bas
petcat -w2 -o high-or-low.prg -- clean.bas
c1541 -format "high-or-low,01" d64 work.d64 -attach work.d64 -write high-or-low.prg "high-or-low"
x64sc -autostart "work.d64:high-or-low"
