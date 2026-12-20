#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < mine-layer.bas | tr -d '\r' > clean.bas
petcat -w2 -o mine-layer.prg -- clean.bas
c1541 -format "mine-layer,01" d64 work.d64 -attach work.d64 -write mine-layer.prg "mine-layer"
x64sc -autostart "work.d64:mine-layer"
