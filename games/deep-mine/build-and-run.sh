#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o deep-mine.prg deep-mine.s
c1541 -format "deep-mine,01" d64 work.d64 -attach work.d64 -write deep-mine.prg "deep-mine"
x64sc -autostart "work.d64:deep-mine"
