#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < fleet-hunter.bas | tr -d '\r' > clean.bas
petcat -w2 -o fleet-hunter.prg -- clean.bas
c1541 -format "fleet-hunter,01" d64 work.d64 -attach work.d64 -write fleet-hunter.prg "fleet-hunter"
x64sc -autostart "work.d64:fleet-hunter"
