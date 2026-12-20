#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < twin-springs.bas | tr -d '\r' > clean.bas
petcat -w2 -o twin-springs.prg -- clean.bas
c1541 -format "twin-springs,01" d64 work.d64 -attach work.d64 -write twin-springs.prg "twin-springs"
x64sc -autostart "work.d64:twin-springs"
