#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < nine-lives-jump.bas | tr -d '\r' > clean.bas
petcat -w2 -o nine-lives-jump.prg -- clean.bas
c1541 -format "nine-lives-jump,01" d64 work.d64 -attach work.d64 -write nine-lives-jump.prg "nine-lives-jump"
x64sc -autostart "work.d64:nine-lives-jump"
