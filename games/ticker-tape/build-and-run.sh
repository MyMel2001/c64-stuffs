#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ticker-tape.bas | tr -d '\r' > clean.bas
petcat -w2 -o ticker-tape.prg -- clean.bas
c1541 -format "ticker-tape,01" d64 work.d64 -attach work.d64 -write ticker-tape.prg "ticker-tape"
x64sc -autostart "work.d64:ticker-tape"
