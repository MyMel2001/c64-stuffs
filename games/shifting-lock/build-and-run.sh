#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < shifting-lock.bas | tr -d '\r' > clean.bas
petcat -w2 -o shifting-lock.prg -- clean.bas
c1541 -format "shifting-lock,01" d64 work.d64 -attach work.d64 -write shifting-lock.prg "shifting-lock"
x64sc -autostart "work.d64:shifting-lock"
