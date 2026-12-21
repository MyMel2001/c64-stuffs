#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < dial-buttons.bas | tr -d '\r' > clean.bas
petcat -w2 -o dial-buttons.prg -- clean.bas
c1541 -format "dial-buttons,01" d64 work.d64 -attach work.d64 -write dial-buttons.prg "dial-buttons"
x64sc -autostart "work.d64:dial-buttons"
