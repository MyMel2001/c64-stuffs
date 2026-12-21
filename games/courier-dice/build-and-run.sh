#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < courier-dice.bas | tr -d '\r' > clean.bas
petcat -w2 -o courier-dice.prg -- clean.bas
c1541 -format "courier-dice,01" d64 work.d64 -attach work.d64 -write courier-dice.prg "courier-dice"
x64sc -autostart "work.d64:courier-dice"
