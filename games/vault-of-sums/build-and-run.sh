#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < vault-of-sums.bas | tr -d '\r' > clean.bas
petcat -w2 -o vault-of-sums.prg -- clean.bas
c1541 -format "vault-of-sums,01" d64 work.d64 -attach work.d64 -write vault-of-sums.prg "vault-of-sums"
x64sc -autostart "work.d64:vault-of-sums"
