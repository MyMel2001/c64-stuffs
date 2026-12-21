#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < sorting-network.bas | tr -d '\r' > clean.bas
petcat -w2 -o sorting-network.prg -- clean.bas
c1541 -format "sorting-network,01" d64 work.d64 -attach work.d64 -write sorting-network.prg "sorting-network"
x64sc -autostart "work.d64:sorting-network"
