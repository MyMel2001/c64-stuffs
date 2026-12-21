#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < chute-chooser.bas | tr -d '\r' > clean.bas
petcat -w2 -o chute-chooser.prg -- clean.bas
c1541 -format "chute-chooser,01" d64 work.d64 -attach work.d64 -write chute-chooser.prg "chute-chooser"
x64sc -autostart "work.d64:chute-chooser"
