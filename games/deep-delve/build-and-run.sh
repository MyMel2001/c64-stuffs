#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < deep-delve.bas | tr -d '\r' > clean.bas
petcat -w2 -o deep-delve.prg -- clean.bas
c1541 -format "deep-delve,01" d64 work.d64 -attach work.d64 -write deep-delve.prg "deep-delve"
x64sc -autostart "work.d64:deep-delve"
