#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < cheap-commute.bas | tr -d '\r' > clean.bas
petcat -w2 -o cheap-commute.prg -- clean.bas
c1541 -format "cheap-commute,01" d64 work.d64 -attach work.d64 -write cheap-commute.prg "cheap-commute"
x64sc -autostart "work.d64:cheap-commute"
