#!/bin/sh
# quick development build (the real one is build.sh).
set -e
cd "$(dirname "$0")"
python3 tools/gen_all.py > /dev/null
xa $XAFLAGS -XMASM -I src -I gen -l gen/labels.txt -o gen/demood.prg src/demood.s
ls -l gen/demood.prg | awk '{print $5, "bytes"}'
