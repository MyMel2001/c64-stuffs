#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < jumpy-target.bas | tr -d '\r' > clean.bas
petcat -w2 -o jumpy-target.prg -- clean.bas
c1541 -format "jumpy-target,01" d64 work.d64 -attach work.d64 -write jumpy-target.prg "jumpy-target"
x64sc -autostart "work.d64:jumpy-target"
