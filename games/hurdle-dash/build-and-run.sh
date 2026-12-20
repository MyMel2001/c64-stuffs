#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < hurdle-dash.bas | tr -d '\r' > clean.bas
petcat -w2 -o hurdle-dash.prg -- clean.bas
c1541 -format "hurdle-dash,01" d64 work.d64 -attach work.d64 -write hurdle-dash.prg "hurdle-dash"
x64sc -autostart "work.d64:hurdle-dash"
