#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sonar-sweep.bas | tr -d '\r' > clean.bas
petcat -w2 -o sonar-sweep.prg -- clean.bas
c1541 -format "sonar-sweep,01" d64 work.d64 -attach work.d64 -write sonar-sweep.prg "sonar-sweep"
x64sc -autostart "work.d64:sonar-sweep"
