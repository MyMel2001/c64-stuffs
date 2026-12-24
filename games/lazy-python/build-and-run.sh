#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o lazy-python.prg lazy-python.s
c1541 -format "lazy-python,01" d64 work.d64 -attach work.d64 -write lazy-python.prg "lazy-python"
x64sc -autostart "work.d64:lazy-python"
