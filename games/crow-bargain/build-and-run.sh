#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < crow-bargain.bas | tr -d '\r' > clean.bas
petcat -w2 -o crow-bargain.prg -- clean.bas
c1541 -format "crow-bargain,01" d64 work.d64 -attach work.d64 -write crow-bargain.prg "crow-bargain"
x64sc -autostart "work.d64:crow-bargain"
