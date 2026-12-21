#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
tr 'A-Z' 'a-z' < jigsaw-fence.bas | tr -d '\r' > clean.bas
petcat -w2 -o jigsaw-fence.prg -- clean.bas
c1541 -format "jigsaw-fence,01" d64 work.d64 -attach work.d64 -write jigsaw-fence.prg "jigsaw-fence"
x64sc -autostart "work.d64:jigsaw-fence"
