#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < greedy-spawn.bas | tr -d '\r' > clean.bas
petcat -w2 -o greedy-spawn.prg -- clean.bas
c1541 -format "greedy-spawn,01" d64 work.d64 -attach work.d64 -write greedy-spawn.prg "greedy-spawn"
x64sc -autostart "work.d64:greedy-spawn"
