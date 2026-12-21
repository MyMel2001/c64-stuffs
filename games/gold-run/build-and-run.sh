#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < gold-run.bas | tr -d '\r' > clean.bas
petcat -w2 -o gold-run.prg -- clean.bas
c1541 -format "gold-run,01" d64 work.d64 -attach work.d64 -write gold-run.prg "gold-run"
x64sc -autostart "work.d64:gold-run"
