#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < brick-oven-timer.bas | tr -d '\r' > clean.bas
petcat -w2 -o brick-oven-timer.prg -- clean.bas
c1541 -format "brick-oven-timer,01" d64 work.d64 -attach work.d64 -write brick-oven-timer.prg "brick-oven-timer"
x64sc -autostart "work.d64:brick-oven-timer"
