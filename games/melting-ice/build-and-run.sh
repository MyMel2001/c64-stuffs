#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < melting-ice.bas | tr -d '\r' > clean.bas
petcat -w2 -o melting-ice.prg -- clean.bas
c1541 -format "melting-ice,01" d64 work.d64 -attach work.d64 -write melting-ice.prg "melting-ice"
x64sc -autostart "work.d64:melting-ice"
