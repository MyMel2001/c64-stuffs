#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < fake-coin.bas | tr -d '\r' > clean.bas
petcat -w2 -o fake-coin.prg -- clean.bas
c1541 -format "fake-coin,01" d64 work.d64 -attach work.d64 -write fake-coin.prg "fake-coin"
x64sc -autostart "work.d64:fake-coin"
