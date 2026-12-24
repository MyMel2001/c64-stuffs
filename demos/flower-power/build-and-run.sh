#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o flower-power.prg flower-power.s
c1541 -format "flower-power,01" d64 work.d64 -attach work.d64 -write flower-power.prg "flower-power"
x64sc -autostart "work.d64:flower-power"
