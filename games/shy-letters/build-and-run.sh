#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < shy-letters.bas | tr -d '\r' > clean.bas
petcat -w2 -o shy-letters.prg -- clean.bas
c1541 -format "shy-letters,01" d64 work.d64 -attach work.d64 -write shy-letters.prg "shy-letters"
x64sc -autostart "work.d64:shy-letters"
