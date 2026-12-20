#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < double-hop.bas | tr -d '\r' > clean.bas
petcat -w2 -o double-hop.prg -- clean.bas
c1541 -format "double-hop,01" d64 work.d64 -attach work.d64 -write double-hop.prg "double-hop"
x64sc -autostart "work.d64:double-hop"
