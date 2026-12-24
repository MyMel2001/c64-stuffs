#!/bin/sh
# Builds every game into build/<folder>/: <name>.prg and <name>.d64
# Then writes a playable web page for each into build/<folder>/index.html, and build/index.html
# The machine code games (<folder>/<folder>.s) need xa and the shared engine in ../engine/asm.
# Usage: ./build.sh            build everything
#        ./build.sh sky-stacker ...   build only the named folders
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
  # games with their own build script (machine code ones)
  if [ -f "$dir/build.sh" ]; then
    if command -v xa >/dev/null && command -v python3 >/dev/null; then
      if sh "$dir/build.sh" >/dev/null; then ok=$((ok+1)); else failed="$failed $dir"; fi
    elif [ "$named" = 0 ]; then
      echo "skipping $dir (needs xa and python3)" >&2
    else
      failed="$failed $dir(needs-xa)"
    fi
    continue
  fi
  # machine code games: <folder>/<folder>.s, built with xa and the shared engine in ../engine/asm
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
    [ "$name" = clean ] && continue
    found=1
    out="build/$dir"
    disk="$out/$name.d64"
    mkdir -p "$out"
    rm -f "$out/$name.prg"
    # petcat wants lower case source
    if tr 'A-Z' 'a-z' < "$src" | tr -d '\r' > "$out/$name.lower.bas" &&
       petcat -w2 -o "$out/$name.prg" -- "$out/$name.lower.bas" >/dev/null &&
       [ -s "$out/$name.prg" ]; then
      # keep an existing disk so saved high scores survive a rebuild
      if [ -f "$disk" ]; then
        c1541 -attach "$disk" -delete "$name" >/dev/null 2>&1 || true
      else
        c1541 -format "$name,01" d64 "$disk" >/dev/null
      fi
      if c1541 -attach "$disk" -write "$out/$name.prg" "$name" >/dev/null; then
        ok=$((ok+1))
      else
        failed="$failed $dir"
      fi
    else
      failed="$failed $dir"
    fi
    rm -f "$out/$name.lower.bas"
  done
  # folders without BASIC source are only an error when asked for by name
  [ "$found" = 1 ] || [ "$named" = 0 ] || failed="$failed $dir(no-source)"
done
echo "Built $ok game(s) into build/"
# a web page for every disk in build/, and build/index.html to choose from
if command -v python3 >/dev/null; then
  python3 ../web/build.py games || failed="$failed web-pages"
else
  echo "skipping the web pages (needs python3)" >&2
fi
if [ -n "$failed" ]; then
  echo "FAILED:$failed" >&2
  exit 1
fi
