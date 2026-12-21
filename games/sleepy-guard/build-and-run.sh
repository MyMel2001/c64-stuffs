#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sleepy-guard.bas | tr -d '\r' > clean.bas
petcat -w2 -o sleepy-guard.prg -- clean.bas
c1541 -format "sleepy-guard,01" d64 work.d64 -attach work.d64 -write sleepy-guard.prg "sleepy-guard"
x64sc -autostart "work.d64:sleepy-guard"
