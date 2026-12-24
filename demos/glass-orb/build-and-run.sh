#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o glass-orb.prg glass-orb.s
c1541 -format "glass-orb,01" d64 work.d64 -attach work.d64 -write glass-orb.prg "glass-orb"
x64sc -autostart "work.d64:glass-orb"
