#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < fruit-catcher.bas | tr -d '\r' > clean.bas
petcat -w2 -o fruit-catcher.prg -- clean.bas
c1541 -format "fruit-catcher,01" d64 work.d64 -attach work.d64 -write fruit-catcher.prg "fruit-catcher"
x64sc -autostart "work.d64:fruit-catcher"
