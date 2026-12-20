#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < right-key.bas | tr -d '\r' > clean.bas
petcat -w2 -o right-key.prg -- clean.bas
c1541 -format "right-key,01" d64 work.d64 -attach work.d64 -write right-key.prg "right-key"
x64sc -autostart "work.d64:right-key"
