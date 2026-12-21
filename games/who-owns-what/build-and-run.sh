#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < who-owns-what.bas | tr -d '\r' > clean.bas
petcat -w2 -o who-owns-what.prg -- clean.bas
c1541 -format "who-owns-what,01" d64 work.d64 -attach work.d64 -write who-owns-what.prg "who-owns-what"
x64sc -autostart "work.d64:who-owns-what"
