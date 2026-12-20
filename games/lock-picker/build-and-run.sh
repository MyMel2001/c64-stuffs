#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lock-picker.bas | tr -d '\r' > clean.bas
petcat -w2 -o lock-picker.prg -- clean.bas
c1541 -format "lock-picker,01" d64 work.d64 -attach work.d64 -write lock-picker.prg "lock-picker"
x64sc -autostart "work.d64:lock-picker"
