#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < no-shortcut.bas | tr -d '\r' > clean.bas
petcat -w2 -o no-shortcut.prg -- clean.bas
c1541 -format "no-shortcut,01" d64 work.d64 -attach work.d64 -write no-shortcut.prg "no-shortcut"
x64sc -autostart "work.d64:no-shortcut"
