#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < three-is-trouble.bas | tr -d '\r' > clean.bas
petcat -w2 -o three-is-trouble.prg -- clean.bas
c1541 -format "three-is-trouble,01" d64 work.d64 -attach work.d64 -write three-is-trouble.prg "three-is-trouble"
x64sc -autostart "work.d64:three-is-trouble"
