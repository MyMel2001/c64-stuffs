#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lost-letter.bas | tr -d '\r' > clean.bas
petcat -w2 -o lost-letter.prg -- clean.bas
c1541 -format "lost-letter,01" d64 work.d64 -attach work.d64 -write lost-letter.prg "lost-letter"
x64sc -autostart "work.d64:lost-letter"
