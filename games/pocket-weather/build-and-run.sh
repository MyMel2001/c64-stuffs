#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pocket-weather.bas | tr -d '\r' > clean.bas
petcat -w2 -o pocket-weather.prg -- clean.bas
c1541 -format "pocket-weather,01" d64 work.d64 -attach work.d64 -write pocket-weather.prg "pocket-weather"
x64sc -autostart "work.d64:pocket-weather"
