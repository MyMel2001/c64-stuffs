#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < karaoke-night.bas | tr -d '\r' > clean.bas
petcat -w2 -o karaoke-night.prg -- clean.bas
c1541 -format "karaoke-night,01" d64 work.d64 -attach work.d64 -write karaoke-night.prg "karaoke-night"
x64sc -autostart "work.d64:karaoke-night"
