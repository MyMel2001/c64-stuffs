#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < domino-gardener.bas | tr -d '\r' > clean.bas
petcat -w2 -o domino-gardener.prg -- clean.bas
c1541 -format "domino-gardener,01" d64 work.d64 -attach work.d64 -write domino-gardener.prg "domino-gardener"
x64sc -autostart "work.d64:domino-gardener"
