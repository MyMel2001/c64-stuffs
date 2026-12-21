#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < torus-slide.bas | tr -d '\r' > clean.bas
petcat -w2 -o torus-slide.prg -- clean.bas
c1541 -format "torus-slide,01" d64 work.d64 -attach work.d64 -write torus-slide.prg "torus-slide"
x64sc -autostart "work.d64:torus-slide"
