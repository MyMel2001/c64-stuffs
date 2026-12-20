#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lights-out.bas | tr -d '\r' > clean.bas
petcat -w2 -o lights-out.prg -- clean.bas
c1541 -format "lights-out,01" d64 work.d64 -attach work.d64 -write lights-out.prg "lights-out"
x64sc -autostart "work.d64:lights-out"
