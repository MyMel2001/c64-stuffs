#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < shy-exit.bas | tr -d '\r' > clean.bas
petcat -w2 -o shy-exit.prg -- clean.bas
c1541 -format "shy-exit,01" d64 work.d64 -attach work.d64 -write shy-exit.prg "shy-exit"
x64sc -autostart "work.d64:shy-exit"
