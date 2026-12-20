#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < slow-turret.bas | tr -d '\r' > clean.bas
petcat -w2 -o slow-turret.prg -- clean.bas
c1541 -format "slow-turret,01" d64 work.d64 -attach work.d64 -write slow-turret.prg "slow-turret"
x64sc -autostart "work.d64:slow-turret"
