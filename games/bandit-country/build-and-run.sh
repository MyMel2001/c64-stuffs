#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bandit-country.bas | tr -d '\r' > clean.bas
petcat -w2 -o bandit-country.prg -- clean.bas
c1541 -format "bandit-country,01" d64 work.d64 -attach work.d64 -write bandit-country.prg "bandit-country"
x64sc -autostart "work.d64:bandit-country"
