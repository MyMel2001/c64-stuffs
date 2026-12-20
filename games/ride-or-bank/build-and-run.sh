#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < ride-or-bank.bas | tr -d '\r' > clean.bas
petcat -w2 -o ride-or-bank.prg -- clean.bas
c1541 -format "ride-or-bank,01" d64 work.d64 -attach work.d64 -write ride-or-bank.prg "ride-or-bank"
x64sc -autostart "work.d64:ride-or-bank"
