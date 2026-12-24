#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o gas-giant.prg gas-giant.s
c1541 -format "gas-giant,01" d64 work.d64 -attach work.d64 -write gas-giant.prg "gas-giant"
x64sc -autostart "work.d64:gas-giant"
