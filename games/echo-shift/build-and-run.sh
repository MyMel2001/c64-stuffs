#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < echo-shift.bas | tr -d '\r' > clean.bas
petcat -w2 -o echo-shift.prg -- clean.bas
c1541 -format "echo-shift,01" d64 work.d64 -attach work.d64 -write echo-shift.prg "echo-shift"
x64sc -autostart "work.d64:echo-shift"
