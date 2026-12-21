#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < door-keys.bas | tr -d '\r' > clean.bas
petcat -w2 -o door-keys.prg -- clean.bas
c1541 -format "door-keys,01" d64 work.d64 -attach work.d64 -write door-keys.prg "door-keys"
x64sc -autostart "work.d64:door-keys"
