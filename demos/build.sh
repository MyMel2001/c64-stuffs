#!/bin/sh
# Builds every demo into build/<folder>/: <name>.prg and <name>.d64
# Then writes a playable web page for each into build/<folder>/index.html, and build/index.html
# Usage: ./build.sh              build everything
#        ./build.sh matrix-rain  build only the named folders
# The machine code demos need xa (the xa65 assembler); the song and picture data are already in each folder.
# Still Alive is built too when still-alive/STILLALIVE.BAS (your QBASIC source) exists.
set -e
CDPATH= cd -- "$(dirname "$0")"
command -v petcat >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
for tool in petcat c1541; do
  command -v "$tool" >/dev/null || { echo "build.sh: $tool not found (install VICE)" >&2; exit 1; }
done
named=$#
[ $# -gt 0 ] || set -- */
ok=0
failed=""
for dir in "$@"; do
  dir=${dir%/}
  [ "$dir" = build ] && continue
  if [ "$dir" = still-alive ]; then
    # built from your own QBASIC source with converter, not from a .bas here
    if [ -f still-alive/STILLALIVE.BAS ]; then
      still-alive/build.sh still-alive/STILLALIVE.BAS && ok=$((ok+1)) || failed="$failed still-alive"
    elif [ "$named" != 0 ]; then
      echo "still-alive: save your QBASIC source as still-alive/STILLALIVE.BAS first" >&2
      failed="$failed still-alive(no-source)"
    else
      echo "skipping still-alive: no still-alive/STILLALIVE.BAS (see still-alive/README.md)"
    fi
    continue
  fi
  # machine code demos: <folder>/<folder>.s, built with xa and the shared engine in ../engine/asm
  if [ -f "$dir/$dir.s" ]; then
    if command -v xa >/dev/null; then
      out="build/$dir"
      short=$(printf '%.16s' "$dir")
      short=${short%-}
      mkdir -p "$out"
      rm -f "$out/$dir.d64"
      if (cd "$dir" && xa -XCA65 -I ../../engine/asm -o "../$out/$dir.prg" "$dir.s") &&
         c1541 -format "$short,01" d64 "$out/$dir.d64" >/dev/null &&
         c1541 -attach "$out/$dir.d64" -write "$out/$dir.prg" "$short" >/dev/null; then
        ok=$((ok+1))
      else
        failed="$failed $dir"
      fi
    elif [ "$named" = 0 ]; then
      echo "skipping $dir (needs xa)" >&2
    else
      failed="$failed $dir(needs-xa)"
    fi
    continue
  fi
  found=0
  for src in "$dir"/*.bas; do
    [ -f "$src" ] || continue
    name=$(basename "$src" .bas)
    found=1
    out="build/$dir"
    mkdir -p "$out"
    rm -f "$out/$name.prg"
    # petcat wants lower case source
    if tr 'A-Z' 'a-z' < "$src" | tr -d '\r' > "$out/$name.lower.bas" &&
       petcat -w2 -o "$out/$name.prg" -- "$out/$name.lower.bas" >/dev/null &&
       [ -s "$out/$name.prg" ]; then
      rm -f "$out/$name.d64"
      c1541 -format "$name,01" d64 "$out/$name.d64" >/dev/null
      if c1541 -attach "$out/$name.d64" -write "$out/$name.prg" "$name" >/dev/null; then
        ok=$((ok+1))
      else
        failed="$failed $dir"
      fi
    else
      failed="$failed $dir"
    fi
    rm -f "$out/$name.lower.bas"
  done
  [ "$found" = 1 ] || [ "$named" = 0 ] || failed="$failed $dir(no-source)"
done
echo "built $ok demo(s)"
# a web page for every disk in build/, and build/index.html to choose from
if command -v python3 >/dev/null; then
  python3 ../web/build.py demos || failed="$failed web-pages"
else
  echo "skipping the web pages (needs python3)" >&2
fi
[ -z "$failed" ] || { echo "FAILED:$failed" >&2; exit 1; }
