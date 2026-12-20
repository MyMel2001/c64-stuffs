#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < duck-and-jump.bas | tr -d '\r' > clean.bas
petcat -w2 -o duck-and-jump.prg -- clean.bas
c1541 -format "duck-and-jump,01" d64 work.d64 -attach work.d64 -write duck-and-jump.prg "duck-and-jump"
x64sc -autostart "work.d64:duck-and-jump"
