#!/bin/sh
# Builds DEMOOD into ../build/demood/: demood.prg and demood.d64
# Needs: xa (the xa65 assembler), python3 and VICE's c1541.
set -e
CDPATH= cd -- "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
for tool in xa python3 c1541; do
  command -v "$tool" >/dev/null || { echo "demood/build.sh: $tool not found" >&2; exit 1; }
done
out=../build/demood
mkdir -p "$out" gen
python3 tools/gen_all.py >/dev/null
xa -XMASM -I src -I gen -l gen/labels.txt -o "$out/demood.prg" src/demood.s 2>gen/xa.log || { cat gen/xa.log >&2; exit 1; }
disk="$out/demood.d64"
# keep an existing disk, replace only the program
if [ -f "$disk" ]; then
  c1541 -attach "$disk" -delete demood >/dev/null 2>&1 || true
else
  c1541 -format "demood,01" d64 "$disk" >/dev/null
fi
c1541 -attach "$disk" -write "$out/demood.prg" demood >/dev/null
ls -l "$out/demood.prg" | awk '{print "demood.prg", $5, "bytes"}'
