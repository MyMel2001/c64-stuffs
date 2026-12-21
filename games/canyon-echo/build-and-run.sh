#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < canyon-echo.bas | tr -d '\r' > clean.bas
petcat -w2 -o canyon-echo.prg -- clean.bas
c1541 -format "canyon-echo,01" d64 work.d64 -attach work.d64 -write canyon-echo.prg "canyon-echo"
x64sc -autostart "work.d64:canyon-echo"
