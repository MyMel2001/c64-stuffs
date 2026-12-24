#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o viper-pit.prg viper-pit.s
c1541 -format "viper-pit,01" d64 work.d64 -attach work.d64 -write viper-pit.prg "viper-pit"
x64sc -autostart "work.d64:viper-pit"
