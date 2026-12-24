#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o ringed-world.prg ringed-world.s
c1541 -format "ringed-world,01" d64 work.d64 -attach work.d64 -write ringed-world.prg "ringed-world"
x64sc -autostart "work.d64:ringed-world"
