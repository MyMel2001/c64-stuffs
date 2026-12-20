#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < aces-wild.bas | tr -d '\r' > clean.bas
petcat -w2 -o aces-wild.prg -- clean.bas
c1541 -format "aces-wild,01" d64 work.d64 -attach work.d64 -write aces-wild.prg "aces-wild"
x64sc -autostart "work.d64:aces-wild"
