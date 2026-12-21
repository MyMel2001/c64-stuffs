#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < robbers-row.bas | tr -d '\r' > clean.bas
petcat -w2 -o robbers-row.prg -- clean.bas
c1541 -format "robbers-row,01" d64 work.d64 -attach work.d64 -write robbers-row.prg "robbers-row"
x64sc -autostart "work.d64:robbers-row"
