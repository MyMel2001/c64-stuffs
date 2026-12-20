#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < knight-watch.bas | tr -d '\r' > clean.bas
petcat -w2 -o knight-watch.prg -- clean.bas
c1541 -format "knight-watch,01" d64 work.d64 -attach work.d64 -write knight-watch.prg "knight-watch"
x64sc -autostart "work.d64:knight-watch"
