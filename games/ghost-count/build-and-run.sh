#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ghost-count.bas | tr -d '\r' > clean.bas
petcat -w2 -o ghost-count.prg -- clean.bas
c1541 -format "ghost-count,01" d64 work.d64 -attach work.d64 -write ghost-count.prg "ghost-count"
x64sc -autostart "work.d64:ghost-count"
