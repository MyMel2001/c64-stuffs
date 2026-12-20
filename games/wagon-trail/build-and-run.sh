#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < wagon-trail.bas | tr -d '\r' > clean.bas
petcat -w2 -o wagon-trail.prg -- clean.bas
c1541 -format "wagon-trail,01" d64 work.d64 -attach work.d64 -write wagon-trail.prg "wagon-trail"
x64sc -autostart "work.d64:wagon-trail"
