#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < code-cracker.bas | tr -d '\r' > clean.bas
petcat -w2 -o code-cracker.prg -- clean.bas
c1541 -format "code-cracker,01" d64 work.d64 -attach work.d64 -write code-cracker.prg "code-cracker"
x64sc -autostart "work.d64:code-cracker"
