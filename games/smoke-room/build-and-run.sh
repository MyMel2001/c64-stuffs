#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < smoke-room.bas | tr -d '\r' > clean.bas
petcat -w2 -o smoke-room.prg -- clean.bas
c1541 -format "smoke-room,01" d64 work.d64 -attach work.d64 -write smoke-room.prg "smoke-room"
x64sc -autostart "work.d64:smoke-room"
