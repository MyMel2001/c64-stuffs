#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < derby-day.bas | tr -d '\r' > clean.bas
petcat -w2 -o derby-day.prg -- clean.bas
c1541 -format "derby-day,01" d64 work.d64 -attach work.d64 -write derby-day.prg "derby-day"
x64sc -autostart "work.d64:derby-day"
