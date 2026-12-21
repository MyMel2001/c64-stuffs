#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < round-table.bas | tr -d '\r' > clean.bas
petcat -w2 -o round-table.prg -- clean.bas
c1541 -format "round-table,01" d64 work.d64 -attach work.d64 -write round-table.prg "round-table"
x64sc -autostart "work.d64:round-table"
