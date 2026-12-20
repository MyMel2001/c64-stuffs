#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < dim-sonar.bas | tr -d '\r' > clean.bas
petcat -w2 -o dim-sonar.prg -- clean.bas
c1541 -format "dim-sonar,01" d64 work.d64 -attach work.d64 -write dim-sonar.prg "dim-sonar"
x64sc -autostart "work.d64:dim-sonar"
