#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < cat-patrol.bas | tr -d '\r' > clean.bas
petcat -w2 -o cat-patrol.prg -- clean.bas
c1541 -format "cat-patrol,01" d64 work.d64 -attach work.d64 -write cat-patrol.prg "cat-patrol"
x64sc -autostart "work.d64:cat-patrol"
