#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < backpack-picnic.bas | tr -d '\r' > clean.bas
petcat -w2 -o backpack-picnic.prg -- clean.bas
c1541 -format "backpack-picnic,01" d64 work.d64 -attach work.d64 -write backpack-picnic.prg "backpack-picnic"
x64sc -autostart "work.d64:backpack-picnic"
