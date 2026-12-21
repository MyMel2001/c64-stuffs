#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < shell-dash.bas | tr -d '\r' > clean.bas
petcat -w2 -o shell-dash.prg -- clean.bas
c1541 -format "shell-dash,01" d64 work.d64 -attach work.d64 -write shell-dash.prg "shell-dash"
x64sc -autostart "work.d64:shell-dash"
