#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sky-stacker.bas | tr -d '\r' > clean.bas
petcat -w2 -o sky-stacker.prg -- clean.bas
c1541 -format "sky-stacker,01" d64 work.d64 -attach work.d64 -write sky-stacker.prg "sky-stacker"
x64sc -autostart "work.d64:sky-stacker"
