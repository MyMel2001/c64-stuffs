#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < orbit-shuffle.bas | tr -d '\r' > clean.bas
petcat -w2 -o orbit-shuffle.prg -- clean.bas
c1541 -format "orbit-shuffle,01" d64 work.d64 -attach work.d64 -write orbit-shuffle.prg "orbit-shuffle"
x64sc -autostart "work.d64:orbit-shuffle"
