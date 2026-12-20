#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < moving-gaps.bas | tr -d '\r' > clean.bas
petcat -w2 -o moving-gaps.prg -- clean.bas
c1541 -format "moving-gaps,01" d64 work.d64 -attach work.d64 -write moving-gaps.prg "moving-gaps"
x64sc -autostart "work.d64:moving-gaps"
