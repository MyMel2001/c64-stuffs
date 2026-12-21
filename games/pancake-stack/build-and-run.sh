#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pancake-stack.bas | tr -d '\r' > clean.bas
petcat -w2 -o pancake-stack.prg -- clean.bas
c1541 -format "pancake-stack,01" d64 work.d64 -attach work.d64 -write pancake-stack.prg "pancake-stack"
x64sc -autostart "work.d64:pancake-stack"
