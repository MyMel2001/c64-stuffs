#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < backward-words.bas | tr -d '\r' > clean.bas
petcat -w2 -o backward-words.prg -- clean.bas
c1541 -format "backward-words,01" d64 work.d64 -attach work.d64 -write backward-words.prg "backward-words"
x64sc -autostart "work.d64:backward-words"
