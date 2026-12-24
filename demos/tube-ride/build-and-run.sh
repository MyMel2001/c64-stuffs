#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o tube-ride.prg tube-ride.s
c1541 -format "tube-ride,01" d64 work.d64 -attach work.d64 -write tube-ride.prg "tube-ride"
x64sc -autostart "work.d64:tube-ride"
