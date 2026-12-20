#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < hidden-zone.bas | tr -d '\r' > clean.bas
petcat -w2 -o hidden-zone.prg -- clean.bas
c1541 -format "hidden-zone,01" d64 work.d64 -attach work.d64 -write hidden-zone.prg "hidden-zone"
x64sc -autostart "work.d64:hidden-zone"
