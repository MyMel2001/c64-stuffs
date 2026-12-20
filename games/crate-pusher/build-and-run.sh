#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < crate-pusher.bas | tr -d '\r' > clean.bas
petcat -w2 -o crate-pusher.prg -- clean.bas
c1541 -format "crate-pusher,01" d64 work.d64 -attach work.d64 -write crate-pusher.prg "crate-pusher"
x64sc -autostart "work.d64:crate-pusher"
