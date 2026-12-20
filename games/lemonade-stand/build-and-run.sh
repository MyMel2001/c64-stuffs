#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lemonade-stand.bas | tr -d '\r' > clean.bas
petcat -w2 -o lemonade-stand.prg -- clean.bas
c1541 -format "lemonade-stand,01" d64 work.d64 -attach work.d64 -write lemonade-stand.prg "lemonade-stand"
x64sc -autostart "work.d64:lemonade-stand"
