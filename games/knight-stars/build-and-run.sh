#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < knight-stars.bas | tr -d '\r' > clean.bas
petcat -w2 -o knight-stars.prg -- clean.bas
c1541 -format "knight-stars,01" d64 work.d64 -attach work.d64 -write knight-stars.prg "knight-stars"
x64sc -autostart "work.d64:knight-stars"
