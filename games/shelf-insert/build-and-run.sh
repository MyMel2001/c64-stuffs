#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < shelf-insert.bas | tr -d '\r' > clean.bas
petcat -w2 -o shelf-insert.prg -- clean.bas
c1541 -format "shelf-insert,01" d64 work.d64 -attach work.d64 -write shelf-insert.prg "shelf-insert"
x64sc -autostart "work.d64:shelf-insert"
