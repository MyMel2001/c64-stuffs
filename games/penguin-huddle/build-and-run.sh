#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < penguin-huddle.bas | tr -d '\r' > clean.bas
petcat -w2 -o penguin-huddle.prg -- clean.bas
c1541 -format "penguin-huddle,01" d64 work.d64 -attach work.d64 -write penguin-huddle.prg "penguin-huddle"
x64sc -autostart "work.d64:penguin-huddle"
