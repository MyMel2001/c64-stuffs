#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < word-rescue.bas | tr -d '\r' > clean.bas
petcat -w2 -o word-rescue.prg -- clean.bas
c1541 -format "word-rescue,01" d64 work.d64 -attach work.d64 -write word-rescue.prg "word-rescue"
x64sc -autostart "work.d64:word-rescue"
