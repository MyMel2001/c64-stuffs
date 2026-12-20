#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < split-lane.bas | tr -d '\r' > clean.bas
petcat -w2 -o split-lane.prg -- clean.bas
c1541 -format "split-lane,01" d64 work.d64 -attach work.d64 -write split-lane.prg "split-lane"
x64sc -autostart "work.d64:split-lane"
