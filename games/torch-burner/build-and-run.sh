#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < torch-burner.bas | tr -d '\r' > clean.bas
petcat -w2 -o torch-burner.prg -- clean.bas
c1541 -format "torch-burner,01" d64 work.d64 -attach work.d64 -write torch-burner.prg "torch-burner"
x64sc -autostart "work.d64:torch-burner"
