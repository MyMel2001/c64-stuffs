#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ball-collider.bas | tr -d '\r' > clean.bas
petcat -w2 -o ball-collider.prg -- clean.bas
c1541 -format "ball-collider,01" d64 work.d64 -attach work.d64 -write ball-collider.prg "ball-collider"
x64sc -autostart "work.d64:ball-collider"
