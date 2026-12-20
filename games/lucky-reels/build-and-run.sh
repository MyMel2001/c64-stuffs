#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lucky-reels.bas | tr -d '\r' > clean.bas
petcat -w2 -o lucky-reels.prg -- clean.bas
c1541 -format "lucky-reels,01" d64 work.d64 -attach work.d64 -write lucky-reels.prg "lucky-reels"
x64sc -autostart "work.d64:lucky-reels"
