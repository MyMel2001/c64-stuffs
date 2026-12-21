#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < generative-garden.bas | tr -d '\r' > clean.bas
petcat -w2 -o generative-garden.prg -- clean.bas
c1541 -format "generative-garden,01" d64 work.d64 -attach work.d64 -write generative-garden.prg "generative-garden"
x64sc -autostart "work.d64:generative-garden"
