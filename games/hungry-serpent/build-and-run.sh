#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < hungry-serpent.bas | tr -d '\r' > clean.bas
petcat -w2 -o hungry-serpent.prg -- clean.bas
c1541 -format "hungry-serpent,01" d64 work.d64 -attach work.d64 -write hungry-serpent.prg "hungry-serpent"
x64sc -autostart "work.d64:hungry-serpent"
