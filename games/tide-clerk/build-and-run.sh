#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < tide-clerk.bas | tr -d '\r' > clean.bas
petcat -w2 -o tide-clerk.prg -- clean.bas
c1541 -format "tide-clerk,01" d64 work.d64 -attach work.d64 -write tide-clerk.prg "tide-clerk"
x64sc -autostart "work.d64:tide-clerk"
