#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < high-winds.bas | tr -d '\r' > clean.bas
petcat -w2 -o high-winds.prg -- clean.bas
c1541 -format "high-winds,01" d64 work.d64 -attach work.d64 -write high-winds.prg "high-winds"
x64sc -autostart "work.d64:high-winds"
