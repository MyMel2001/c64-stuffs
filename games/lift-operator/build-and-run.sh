#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lift-operator.bas | tr -d '\r' > clean.bas
petcat -w2 -o lift-operator.prg -- clean.bas
c1541 -format "lift-operator,01" d64 work.d64 -attach work.d64 -write lift-operator.prg "lift-operator"
x64sc -autostart "work.d64:lift-operator"
