#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o squash-court.prg squash-court.s
c1541 -format "squash-court,01" d64 work.d64 -attach work.d64 -write squash-court.prg "squash-court"
x64sc -autostart "work.d64:squash-court"
