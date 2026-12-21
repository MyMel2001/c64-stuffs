#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < molehill-mayor.bas | tr -d '\r' > clean.bas
petcat -w2 -o molehill-mayor.prg -- clean.bas
c1541 -format "molehill-mayor,01" d64 work.d64 -attach work.d64 -write molehill-mayor.prg "molehill-mayor"
x64sc -autostart "work.d64:molehill-mayor"
