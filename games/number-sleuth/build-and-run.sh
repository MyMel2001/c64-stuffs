#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < number-sleuth.bas | tr -d '\r' > clean.bas
petcat -w2 -o number-sleuth.prg -- clean.bas
c1541 -format "number-sleuth,01" d64 work.d64 -attach work.d64 -write number-sleuth.prg "number-sleuth"
x64sc -autostart "work.d64:number-sleuth"
