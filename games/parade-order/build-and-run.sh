#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < parade-order.bas | tr -d '\r' > clean.bas
petcat -w2 -o parade-order.prg -- clean.bas
c1541 -format "parade-order,01" d64 work.d64 -attach work.d64 -write parade-order.prg "parade-order"
x64sc -autostart "work.d64:parade-order"
