#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < product-picker.bas | tr -d '\r' > clean.bas
petcat -w2 -o product-picker.prg -- clean.bas
c1541 -format "product-picker,01" d64 work.d64 -attach work.d64 -write product-picker.prg "product-picker"
x64sc -autostart "work.d64:product-picker"
