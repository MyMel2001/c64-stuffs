#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < color-flood.bas | tr -d '\r' > clean.bas
petcat -w2 -o color-flood.prg -- clean.bas
c1541 -format "color-flood,01" d64 work.d64 -attach work.d64 -write color-flood.prg "color-flood"
x64sc -autostart "work.d64:color-flood"
