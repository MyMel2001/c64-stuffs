#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < mandel-blocks.bas | tr -d '\r' > clean.bas
petcat -w2 -o mandel-blocks.prg -- clean.bas
c1541 -format "mandel-blocks,01" d64 work.d64 -attach work.d64 -write mandel-blocks.prg "mandel-blocks"
x64sc -autostart "work.d64:mandel-blocks"
