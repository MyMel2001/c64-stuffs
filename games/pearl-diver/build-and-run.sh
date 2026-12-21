#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pearl-diver.bas | tr -d '\r' > clean.bas
petcat -w2 -o pearl-diver.prg -- clean.bas
c1541 -format "pearl-diver,01" d64 work.d64 -attach work.d64 -write pearl-diver.prg "pearl-diver"
x64sc -autostart "work.d64:pearl-diver"
