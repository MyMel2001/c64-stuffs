#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < rumour-mill.bas | tr -d '\r' > clean.bas
petcat -w2 -o rumour-mill.prg -- clean.bas
c1541 -format "rumour-mill,01" d64 work.d64 -attach work.d64 -write rumour-mill.prg "rumour-mill"
x64sc -autostart "work.d64:rumour-mill"
