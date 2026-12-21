#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < barter-chain.bas | tr -d '\r' > clean.bas
petcat -w2 -o barter-chain.prg -- clean.bas
c1541 -format "barter-chain,01" d64 work.d64 -attach work.d64 -write barter-chain.prg "barter-chain"
x64sc -autostart "work.d64:barter-chain"
