#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < one-at-a-time.bas | tr -d '\r' > clean.bas
petcat -w2 -o one-at-a-time.prg -- clean.bas
c1541 -format "one-at-a-time,01" d64 work.d64 -attach work.d64 -write one-at-a-time.prg "one-at-a-time"
x64sc -autostart "work.d64:one-at-a-time"
