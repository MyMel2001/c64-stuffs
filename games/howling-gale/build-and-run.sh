#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < howling-gale.bas | tr -d '\r' > clean.bas
petcat -w2 -o howling-gale.prg -- clean.bas
c1541 -format "howling-gale,01" d64 work.d64 -attach work.d64 -write howling-gale.prg "howling-gale"
x64sc -autostart "work.d64:howling-gale"
