#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < coat-hooks.bas | tr -d '\r' > clean.bas
petcat -w2 -o coat-hooks.prg -- clean.bas
c1541 -format "coat-hooks,01" d64 work.d64 -attach work.d64 -write coat-hooks.prg "coat-hooks"
x64sc -autostart "work.d64:coat-hooks"
