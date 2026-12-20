#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sky-gunner.bas | tr -d '\r' > clean.bas
petcat -w2 -o sky-gunner.prg -- clean.bas
c1541 -format "sky-gunner,01" d64 work.d64 -attach work.d64 -write sky-gunner.prg "sky-gunner"
x64sc -autostart "work.d64:sky-gunner"
