#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < queue-bakery.bas | tr -d '\r' > clean.bas
petcat -w2 -o queue-bakery.prg -- clean.bas
c1541 -format "queue-bakery,01" d64 work.d64 -attach work.d64 -write queue-bakery.prg "queue-bakery"
x64sc -autostart "work.d64:queue-bakery"
