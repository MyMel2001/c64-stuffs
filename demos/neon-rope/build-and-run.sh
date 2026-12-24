#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o neon-rope.prg neon-rope.s
c1541 -format "neon-rope,01" d64 work.d64 -attach work.d64 -write neon-rope.prg "neon-rope"
x64sc -autostart "work.d64:neon-rope"
