#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < friendly-bunny.bas | tr -d '\r' > clean.bas
petcat -w2 -o friendly-bunny.prg -- clean.bas
c1541 -format "friendly-bunny,01" d64 work.d64 -attach work.d64 -write friendly-bunny.prg "friendly-bunny"
x64sc -autostart "work.d64:friendly-bunny"
