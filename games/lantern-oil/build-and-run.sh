#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lantern-oil.bas | tr -d '\r' > clean.bas
petcat -w2 -o lantern-oil.prg -- clean.bas
c1541 -format "lantern-oil,01" d64 work.d64 -attach work.d64 -write lantern-oil.prg "lantern-oil"
x64sc -autostart "work.d64:lantern-oil"
