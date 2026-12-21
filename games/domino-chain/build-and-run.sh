#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < domino-chain.bas | tr -d '\r' > clean.bas
petcat -w2 -o domino-chain.prg -- clean.bas
c1541 -format "domino-chain,01" d64 work.d64 -attach work.d64 -write domino-chain.prg "domino-chain"
x64sc -autostart "work.d64:domino-chain"
