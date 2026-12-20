#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < deep-line.bas | tr -d '\r' > clean.bas
petcat -w2 -o deep-line.prg -- clean.bas
c1541 -format "deep-line,01" d64 work.d64 -attach work.d64 -write deep-line.prg "deep-line"
x64sc -autostart "work.d64:deep-line"
