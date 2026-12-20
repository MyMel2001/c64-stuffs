#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < linked-rows.bas | tr -d '\r' > clean.bas
petcat -w2 -o linked-rows.prg -- clean.bas
c1541 -format "linked-rows,01" d64 work.d64 -attach work.d64 -write linked-rows.prg "linked-rows"
x64sc -autostart "work.d64:linked-rows"
