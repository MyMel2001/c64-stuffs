#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < beast-cave.bas | tr -d '\r' > clean.bas
petcat -w2 -o beast-cave.prg -- clean.bas
c1541 -format "beast-cave,01" d64 work.d64 -attach work.d64 -write beast-cave.prg "beast-cave"
x64sc -autostart "work.d64:beast-cave"
