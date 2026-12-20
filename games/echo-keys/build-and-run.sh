#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < echo-keys.bas | tr -d '\r' > clean.bas
petcat -w2 -o echo-keys.prg -- clean.bas
c1541 -format "echo-keys,01" d64 work.d64 -attach work.d64 -write echo-keys.prg "echo-keys"
x64sc -autostart "work.d64:echo-keys"
