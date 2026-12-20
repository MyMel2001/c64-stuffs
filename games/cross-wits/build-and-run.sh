#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < cross-wits.bas | tr -d '\r' > clean.bas
petcat -w2 -o cross-wits.prg -- clean.bas
c1541 -format "cross-wits,01" d64 work.d64 -attach work.d64 -write cross-wits.prg "cross-wits"
x64sc -autostart "work.d64:cross-wits"
