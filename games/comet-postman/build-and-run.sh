#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < comet-postman.bas | tr -d '\r' > clean.bas
petcat -w2 -o comet-postman.prg -- clean.bas
c1541 -format "comet-postman,01" d64 work.d64 -attach work.d64 -write comet-postman.prg "comet-postman"
x64sc -autostart "work.d64:comet-postman"
