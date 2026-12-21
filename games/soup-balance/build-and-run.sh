#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < soup-balance.bas | tr -d '\r' > clean.bas
petcat -w2 -o soup-balance.prg -- clean.bas
c1541 -format "soup-balance,01" d64 work.d64 -attach work.d64 -write soup-balance.prg "soup-balance"
x64sc -autostart "work.d64:soup-balance"
