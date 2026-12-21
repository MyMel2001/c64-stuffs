#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < storm-kite.bas | tr -d '\r' > clean.bas
petcat -w2 -o storm-kite.prg -- clean.bas
c1541 -format "storm-kite,01" d64 work.d64 -attach work.d64 -write storm-kite.prg "storm-kite"
x64sc -autostart "work.d64:storm-kite"
