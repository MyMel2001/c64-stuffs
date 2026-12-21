#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < stack-sorter.bas | tr -d '\r' > clean.bas
petcat -w2 -o stack-sorter.prg -- clean.bas
c1541 -format "stack-sorter,01" d64 work.d64 -attach work.d64 -write stack-sorter.prg "stack-sorter"
x64sc -autostart "work.d64:stack-sorter"
