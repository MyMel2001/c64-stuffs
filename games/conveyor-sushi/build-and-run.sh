#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < conveyor-sushi.bas | tr -d '\r' > clean.bas
petcat -w2 -o conveyor-sushi.prg -- clean.bas
c1541 -format "conveyor-sushi,01" d64 work.d64 -attach work.d64 -write conveyor-sushi.prg "conveyor-sushi"
x64sc -autostart "work.d64:conveyor-sushi"
