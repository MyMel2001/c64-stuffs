#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < rolling-pin-rush.bas | tr -d '\r' > clean.bas
petcat -w2 -o rolling-pin-rush.prg -- clean.bas
c1541 -format "rolling-pin-rush,01" d64 work.d64 -attach work.d64 -write rolling-pin-rush.prg "rolling-pin-rush"
x64sc -autostart "work.d64:rolling-pin-rush"
