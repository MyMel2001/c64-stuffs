#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < four-drop.bas | tr -d '\r' > clean.bas
petcat -w2 -o four-drop.prg -- clean.bas
c1541 -format "four-drop,01" d64 work.d64 -attach work.d64 -write four-drop.prg "four-drop"
x64sc -autostart "work.d64:four-drop"
