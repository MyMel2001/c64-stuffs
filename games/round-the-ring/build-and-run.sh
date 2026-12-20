#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < round-the-ring.bas | tr -d '\r' > clean.bas
petcat -w2 -o round-the-ring.prg -- clean.bas
c1541 -format "round-the-ring,01" d64 work.d64 -attach work.d64 -write round-the-ring.prg "round-the-ring"
x64sc -autostart "work.d64:round-the-ring"
