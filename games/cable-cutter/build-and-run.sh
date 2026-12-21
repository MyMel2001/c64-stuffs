#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < cable-cutter.bas | tr -d '\r' > clean.bas
petcat -w2 -o cable-cutter.prg -- clean.bas
c1541 -format "cable-cutter,01" d64 work.d64 -attach work.d64 -write cable-cutter.prg "cable-cutter"
x64sc -autostart "work.d64:cable-cutter"
