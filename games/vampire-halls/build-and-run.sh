#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < vampire-halls.bas | tr -d '\r' > clean.bas
petcat -w2 -o vampire-halls.prg -- clean.bas
c1541 -format "vampire-halls,01" d64 work.d64 -attach work.d64 -write vampire-halls.prg "vampire-halls"
x64sc -autostart "work.d64:vampire-halls"
