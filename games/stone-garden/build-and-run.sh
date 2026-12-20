#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < stone-garden.bas | tr -d '\r' > clean.bas
petcat -w2 -o stone-garden.prg -- clean.bas
c1541 -format "stone-garden,01" d64 work.d64 -attach work.d64 -write stone-garden.prg "stone-garden"
x64sc -autostart "work.d64:stone-garden"
