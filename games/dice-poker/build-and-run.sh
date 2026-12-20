#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < dice-poker.bas | tr -d '\r' > clean.bas
petcat -w2 -o dice-poker.prg -- clean.bas
c1541 -format "dice-poker,01" d64 work.d64 -attach work.d64 -write dice-poker.prg "dice-poker"
x64sc -autostart "work.d64:dice-poker"
