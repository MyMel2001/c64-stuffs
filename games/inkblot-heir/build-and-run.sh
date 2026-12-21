#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < inkblot-heir.bas | tr -d '\r' > clean.bas
petcat -w2 -o inkblot-heir.prg -- clean.bas
c1541 -format "inkblot-heir,01" d64 work.d64 -attach work.d64 -write inkblot-heir.prg "inkblot-heir"
x64sc -autostart "work.d64:inkblot-heir"
