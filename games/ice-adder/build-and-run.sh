#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o ice-adder.prg ice-adder.s
c1541 -format "ice-adder,01" d64 work.d64 -attach work.d64 -write ice-adder.prg "ice-adder"
x64sc -autostart "work.d64:ice-adder"
