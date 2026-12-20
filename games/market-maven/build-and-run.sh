#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < market-maven.bas | tr -d '\r' > clean.bas
petcat -w2 -o market-maven.prg -- clean.bas
c1541 -format "market-maven,01" d64 work.d64 -attach work.d64 -write market-maven.prg "market-maven"
x64sc -autostart "work.d64:market-maven"
