#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < silent-auction.bas | tr -d '\r' > clean.bas
petcat -w2 -o silent-auction.prg -- clean.bas
c1541 -format "silent-auction,01" d64 work.d64 -attach work.d64 -write silent-auction.prg "silent-auction"
x64sc -autostart "work.d64:silent-auction"
