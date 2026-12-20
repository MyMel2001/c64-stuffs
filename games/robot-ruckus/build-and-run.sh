#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < robot-ruckus.bas | tr -d '\r' > clean.bas
petcat -w2 -o robot-ruckus.prg -- clean.bas
c1541 -format "robot-ruckus,01" d64 work.d64 -attach work.d64 -write robot-ruckus.prg "robot-ruckus"
x64sc -autostart "work.d64:robot-ruckus"
