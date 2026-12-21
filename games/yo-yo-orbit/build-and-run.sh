#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < yo-yo-orbit.bas | tr -d '\r' > clean.bas
petcat -w2 -o yo-yo-orbit.prg -- clean.bas
c1541 -format "yo-yo-orbit,01" d64 work.d64 -attach work.d64 -write yo-yo-orbit.prg "yo-yo-orbit"
x64sc -autostart "work.d64:yo-yo-orbit"
