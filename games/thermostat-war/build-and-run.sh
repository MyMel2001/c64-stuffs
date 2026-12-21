#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < thermostat-war.bas | tr -d '\r' > clean.bas
petcat -w2 -o thermostat-war.prg -- clean.bas
c1541 -format "thermostat-war,01" d64 work.d64 -attach work.d64 -write thermostat-war.prg "thermostat-war"
x64sc -autostart "work.d64:thermostat-war"
