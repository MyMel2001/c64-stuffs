#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < hop-swap.bas | tr -d '\r' > clean.bas
petcat -w2 -o hop-swap.prg -- clean.bas
c1541 -format "hop-swap,01" d64 work.d64 -attach work.d64 -write hop-swap.prg "hop-swap"
x64sc -autostart "work.d64:hop-swap"
