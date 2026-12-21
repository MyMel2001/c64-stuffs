#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < moon-phase-lock.bas | tr -d '\r' > clean.bas
petcat -w2 -o moon-phase-lock.prg -- clean.bas
c1541 -format "moon-phase-lock,01" d64 work.d64 -attach work.d64 -write moon-phase-lock.prg "moon-phase-lock"
x64sc -autostart "work.d64:moon-phase-lock"
