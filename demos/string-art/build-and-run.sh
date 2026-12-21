#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < string-art.bas | tr -d '\r' > clean.bas
petcat -w2 -o string-art.prg -- clean.bas
c1541 -format "string-art,01" d64 work.d64 -attach work.d64 -write string-art.prg "string-art"
x64sc -autostart "work.d64:string-art"
