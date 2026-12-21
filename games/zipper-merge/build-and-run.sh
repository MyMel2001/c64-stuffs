#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < zipper-merge.bas | tr -d '\r' > clean.bas
petcat -w2 -o zipper-merge.prg -- clean.bas
c1541 -format "zipper-merge,01" d64 work.d64 -attach work.d64 -write zipper-merge.prg "zipper-merge"
x64sc -autostart "work.d64:zipper-merge"
