#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < reject-pile.bas | tr -d '\r' > clean.bas
petcat -w2 -o reject-pile.prg -- clean.bas
c1541 -format "reject-pile,01" d64 work.d64 -attach work.d64 -write reject-pile.prg "reject-pile"
x64sc -autostart "work.d64:reject-pile"
