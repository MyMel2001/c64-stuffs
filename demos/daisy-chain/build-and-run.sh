#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o daisy-chain.prg daisy-chain.s
c1541 -format "daisy-chain,01" d64 work.d64 -attach work.d64 -write daisy-chain.prg "daisy-chain"
x64sc -autostart "work.d64:daisy-chain"
