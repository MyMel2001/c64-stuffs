#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < one-way-only.bas | tr -d '\r' > clean.bas
petcat -w2 -o one-way-only.prg -- clean.bas
c1541 -format "one-way-only,01" d64 work.d64 -attach work.d64 -write one-way-only.prg "one-way-only"
x64sc -autostart "work.d64:one-way-only"
