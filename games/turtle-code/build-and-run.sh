#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < turtle-code.bas | tr -d '\r' > clean.bas
petcat -w2 -o turtle-code.prg -- clean.bas
c1541 -format "turtle-code,01" d64 work.d64 -attach work.d64 -write turtle-code.prg "turtle-code"
x64sc -autostart "work.d64:turtle-code"
