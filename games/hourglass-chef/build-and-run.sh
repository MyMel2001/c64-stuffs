#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < hourglass-chef.bas | tr -d '\r' > clean.bas
petcat -w2 -o hourglass-chef.prg -- clean.bas
c1541 -format "hourglass-chef,01" d64 work.d64 -attach work.d64 -write hourglass-chef.prg "hourglass-chef"
x64sc -autostart "work.d64:hourglass-chef"
