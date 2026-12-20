#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < jittery-needle.bas | tr -d '\r' > clean.bas
petcat -w2 -o jittery-needle.prg -- clean.bas
c1541 -format "jittery-needle,01" d64 work.d64 -attach work.d64 -write jittery-needle.prg "jittery-needle"
x64sc -autostart "work.d64:jittery-needle"
