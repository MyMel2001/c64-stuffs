#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < odd-colour.bas | tr -d '\r' > clean.bas
petcat -w2 -o odd-colour.prg -- clean.bas
c1541 -format "odd-colour,01" d64 work.d64 -attach work.d64 -write odd-colour.prg "odd-colour"
x64sc -autostart "work.d64:odd-colour"
