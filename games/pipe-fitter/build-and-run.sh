#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < pipe-fitter.bas | tr -d '\r' > clean.bas
petcat -w2 -o pipe-fitter.prg -- clean.bas
c1541 -format "pipe-fitter,01" d64 work.d64 -attach work.d64 -write pipe-fitter.prg "pipe-fitter"
x64sc -autostart "work.d64:pipe-fitter"
