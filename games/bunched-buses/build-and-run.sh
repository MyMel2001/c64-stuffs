#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bunched-buses.bas | tr -d '\r' > clean.bas
petcat -w2 -o bunched-buses.prg -- clean.bas
c1541 -format "bunched-buses,01" d64 work.d64 -attach work.d64 -write bunched-buses.prg "bunched-buses"
x64sc -autostart "work.d64:bunched-buses"
