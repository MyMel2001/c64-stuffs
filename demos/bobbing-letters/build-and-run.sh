#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bobbing-letters.bas | tr -d '\r' > clean.bas
petcat -w2 -o bobbing-letters.prg -- clean.bas
c1541 -format "bobbing-letters,01" d64 work.d64 -attach work.d64 -write bobbing-letters.prg "bobbing-letters"
x64sc -autostart "work.d64:bobbing-letters"
