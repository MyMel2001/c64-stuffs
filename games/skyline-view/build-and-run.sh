#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < skyline-view.bas | tr -d '\r' > clean.bas
petcat -w2 -o skyline-view.prg -- clean.bas
c1541 -format "skyline-view,01" d64 work.d64 -attach work.d64 -write skyline-view.prg "skyline-view"
x64sc -autostart "work.d64:skyline-view"
