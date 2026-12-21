#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < bucket-pour.bas | tr -d '\r' > clean.bas
petcat -w2 -o bucket-pour.prg -- clean.bas
c1541 -format "bucket-pour,01" d64 work.d64 -attach work.d64 -write bucket-pour.prg "bucket-pour"
x64sc -autostart "work.d64:bucket-pour"
