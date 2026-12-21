#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < square-magic.bas | tr -d '\r' > clean.bas
petcat -w2 -o square-magic.prg -- clean.bas
c1541 -format "square-magic,01" d64 work.d64 -attach work.d64 -write square-magic.prg "square-magic"
x64sc -autostart "work.d64:square-magic"
