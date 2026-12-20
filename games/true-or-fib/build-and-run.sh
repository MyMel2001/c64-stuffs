#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < true-or-fib.bas | tr -d '\r' > clean.bas
petcat -w2 -o true-or-fib.prg -- clean.bas
c1541 -format "true-or-fib,01" d64 work.d64 -attach work.d64 -write true-or-fib.prg "true-or-fib"
x64sc -autostart "work.d64:true-or-fib"
