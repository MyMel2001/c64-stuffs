#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < laser-mirrors.bas | tr -d '\r' > clean.bas
petcat -w2 -o laser-mirrors.prg -- clean.bas
c1541 -format "laser-mirrors,01" d64 work.d64 -attach work.d64 -write laser-mirrors.prg "laser-mirrors"
x64sc -autostart "work.d64:laser-mirrors"
