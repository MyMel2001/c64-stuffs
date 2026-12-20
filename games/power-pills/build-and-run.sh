#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < power-pills.bas | tr -d '\r' > clean.bas
petcat -w2 -o power-pills.prg -- clean.bas
c1541 -format "power-pills,01" d64 work.d64 -attach work.d64 -write power-pills.prg "power-pills"
x64sc -autostart "work.d64:power-pills"
