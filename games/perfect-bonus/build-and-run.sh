#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < perfect-bonus.bas | tr -d '\r' > clean.bas
petcat -w2 -o perfect-bonus.prg -- clean.bas
c1541 -format "perfect-bonus,01" d64 work.d64 -attach work.d64 -write perfect-bonus.prg "perfect-bonus"
x64sc -autostart "work.d64:perfect-bonus"
