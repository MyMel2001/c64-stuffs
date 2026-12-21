#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < lamp-post-relay.bas | tr -d '\r' > clean.bas
petcat -w2 -o lamp-post-relay.prg -- clean.bas
c1541 -format "lamp-post-relay,01" d64 work.d64 -attach work.d64 -write lamp-post-relay.prg "lamp-post-relay"
x64sc -autostart "work.d64:lamp-post-relay"
