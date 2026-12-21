#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < fishmonger-clock.bas | tr -d '\r' > clean.bas
petcat -w2 -o fishmonger-clock.prg -- clean.bas
c1541 -format "fishmonger-clock,01" d64 work.d64 -attach work.d64 -write fishmonger-clock.prg "fishmonger-clock"
x64sc -autostart "work.d64:fishmonger-clock"
