#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < dither-tunnel.bas | tr -d '\r' > clean.bas
petcat -w2 -o dither-tunnel.prg -- clean.bas
c1541 -format "dither-tunnel,01" d64 work.d64 -attach work.d64 -write dither-tunnel.prg "dither-tunnel"
x64sc -autostart "work.d64:dither-tunnel"
