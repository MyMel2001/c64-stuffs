#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < black-ice.bas | tr -d '\r' > clean.bas
petcat -w2 -o black-ice.prg -- clean.bas
c1541 -format "black-ice,01" d64 work.d64 -attach work.d64 -write black-ice.prg "black-ice"
x64sc -autostart "work.d64:black-ice"
