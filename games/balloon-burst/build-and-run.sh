#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < balloon-burst.bas | tr -d '\r' > clean.bas
petcat -w2 -o balloon-burst.prg -- clean.bas
c1541 -format "balloon-burst,01" d64 work.d64 -attach work.d64 -write balloon-burst.prg "balloon-burst"
x64sc -autostart "work.d64:balloon-burst"
