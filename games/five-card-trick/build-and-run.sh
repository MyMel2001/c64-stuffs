#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < five-card-trick.bas | tr -d '\r' > clean.bas
petcat -w2 -o five-card-trick.prg -- clean.bas
c1541 -format "five-card-trick,01" d64 work.d64 -attach work.d64 -write five-card-trick.prg "five-card-trick"
x64sc -autostart "work.d64:five-card-trick"
