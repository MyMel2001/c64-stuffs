#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < camel-rider.bas | tr -d '\r' > clean.bas
petcat -w2 -o camel-rider.prg -- clean.bas
c1541 -format "camel-rider,01" d64 work.d64 -attach work.d64 -write camel-rider.prg "camel-rider"
x64sc -autostart "work.d64:camel-rider"
