#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < vowel-price.bas | tr -d '\r' > clean.bas
petcat -w2 -o vowel-price.prg -- clean.bas
c1541 -format "vowel-price,01" d64 work.d64 -attach work.d64 -write vowel-price.prg "vowel-price"
x64sc -autostart "work.d64:vowel-price"
