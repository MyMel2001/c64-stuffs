#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < rewrite-lab.bas | tr -d '\r' > clean.bas
petcat -w2 -o rewrite-lab.prg -- clean.bas
c1541 -format "rewrite-lab,01" d64 work.d64 -attach work.d64 -write rewrite-lab.prg "rewrite-lab"
x64sc -autostart "work.d64:rewrite-lab"
