#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < metronome-thief.bas | tr -d '\r' > clean.bas
petcat -w2 -o metronome-thief.prg -- clean.bas
c1541 -format "metronome-thief,01" d64 work.d64 -attach work.d64 -write metronome-thief.prg "metronome-thief"
x64sc -autostart "work.d64:metronome-thief"
