#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < narrowing-sky.bas | tr -d '\r' > clean.bas
petcat -w2 -o narrowing-sky.prg -- clean.bas
c1541 -format "narrowing-sky,01" d64 work.d64 -attach work.d64 -write narrowing-sky.prg "narrowing-sky"
x64sc -autostart "work.d64:narrowing-sky"
