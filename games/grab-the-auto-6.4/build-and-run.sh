#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < grab-the-auto-6.4.bas | tr -d '\r' > clean.bas
petcat -w2 -o grab-the-auto-6.4.prg -- clean.bas
c1541 -format "grab the auto,01" d64 work.d64 -attach work.d64 -write grab-the-auto-6.4.prg "grab-the-auto"
x64sc -autostart "work.d64:grab-the-auto"
