#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lighthouse-sweep.bas | tr -d '\r' > clean.bas
petcat -w2 -o lighthouse-sweep.prg -- clean.bas
c1541 -format "lighthouse-sweep,01" d64 work.d64 -attach work.d64 -write lighthouse-sweep.prg "lighthouse-sweep"
x64sc -autostart "work.d64:lighthouse-sweep"
