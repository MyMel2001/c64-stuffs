#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < scarce-shells.bas | tr -d '\r' > clean.bas
petcat -w2 -o scarce-shells.prg -- clean.bas
c1541 -format "scarce-shells,01" d64 work.d64 -attach work.d64 -write scarce-shells.prg "scarce-shells"
x64sc -autostart "work.d64:scarce-shells"
