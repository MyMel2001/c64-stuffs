#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < wild-stars.bas | tr -d '\r' > clean.bas
petcat -w2 -o wild-stars.prg -- clean.bas
c1541 -format "wild-stars,01" d64 work.d64 -attach work.d64 -write wild-stars.prg "wild-stars"
x64sc -autostart "work.d64:wild-stars"
