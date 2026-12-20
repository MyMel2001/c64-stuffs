#!/bin/sh
# Copies the files a tool saved on its disk to build/<name>/files/
# Usage: ./export.sh writer
set -e
CDPATH= cd -- "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
[ $# -eq 1 ] || { echo "usage: ./export.sh <tool folder>" >&2; exit 1; }
name=${1%/}
disk="build/$name/$name.d64"
[ -f "$disk" ] || { echo "export.sh: $disk not found" >&2; exit 1; }
out="build/$name/files"
mkdir -p "$out"
c1541 -attach "$disk" -list | sed -n 's/^[0-9]* *"\([^"]*\)" *seq.*/\1/p' | while IFS= read -r file; do
  safe=$(printf '%s' "$file" | tr '/' '-')
  c1541 -attach "$disk" -read "$file,s" "$out/$safe" </dev/null >/dev/null
  echo "$out/$safe"
done
