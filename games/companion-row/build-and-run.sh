#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < companion-row.bas | tr -d '\r' > clean.bas
petcat -w2 -o companion-row.prg -- clean.bas
c1541 -format "companion-row,01" d64 work.d64 -attach work.d64 -write companion-row.prg "companion-row"
x64sc -autostart "work.d64:companion-row"
