#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < frog-swap.bas | tr -d '\r' > clean.bas
petcat -w2 -o frog-swap.prg -- clean.bas
c1541 -format "frog-swap,01" d64 work.d64 -attach work.d64 -write frog-swap.prg "frog-swap"
x64sc -autostart "work.d64:frog-swap"
