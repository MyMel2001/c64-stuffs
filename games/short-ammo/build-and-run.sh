#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < short-ammo.bas | tr -d '\r' > clean.bas
petcat -w2 -o short-ammo.prg -- clean.bas
c1541 -format "short-ammo,01" d64 work.d64 -attach work.d64 -write short-ammo.prg "short-ammo"
x64sc -autostart "work.d64:short-ammo"
