#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < rat-plague.bas | tr -d '\r' > clean.bas
petcat -w2 -o rat-plague.prg -- clean.bas
c1541 -format "rat-plague,01" d64 work.d64 -attach work.d64 -write rat-plague.prg "rat-plague"
x64sc -autostart "work.d64:rat-plague"
