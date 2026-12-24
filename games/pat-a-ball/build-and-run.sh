#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o pat-a-ball.prg pat-a-ball.s
c1541 -format "pat-a-ball,01" d64 work.d64 -attach work.d64 -write pat-a-ball.prg "pat-a-ball"
x64sc -autostart "work.d64:pat-a-ball"
