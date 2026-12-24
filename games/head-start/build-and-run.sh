#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o head-start.prg head-start.s
c1541 -format "head-start,01" d64 work.d64 -attach work.d64 -write head-start.prg "head-start"
x64sc -autostart "work.d64:head-start"
