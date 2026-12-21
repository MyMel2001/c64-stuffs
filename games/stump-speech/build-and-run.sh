#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < stump-speech.bas | tr -d '\r' > clean.bas
petcat -w2 -o stump-speech.prg -- clean.bas
c1541 -format "stump-speech,01" d64 work.d64 -attach work.d64 -write stump-speech.prg "stump-speech"
x64sc -autostart "work.d64:stump-speech"
