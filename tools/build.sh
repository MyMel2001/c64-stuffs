#!/bin/sh
# Builds every tool into build/<folder>/: <name>.prg and <name>.d64
# comix64 is built into build/comix64/comix64.d64 (needs Python 3)
# Then writes a playable web page for each into build/<folder>/index.html, and build/index.html
# Usage: ./build.sh            build everything
#        ./build.sh writer ...   build only the named folders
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
  # comix64 has its own builder, which keeps your files on an existing disk
  if [ "$dir" = comix64 ]; then
    if VICE_BIN=$(dirname "$(command -v c1541)") python3 comix64/build.py build/comix64/comix64.d64 >/dev/null; then
      ok=$((ok+1))
    else
      failed="$failed $dir"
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
    # disk file names are at most 16 characters
    short=$(printf '%.16s' "$name")
    short=${short%-}
    disk="$out/$name.d64"
    mkdir -p "$out"
    rm -f "$out/$name.prg"
    # petcat wants lower case source
    if tr 'A-Z' 'a-z' < "$src" | tr -d '\r' > "$out/$name.lower.bas" &&
       petcat -w2 -o "$out/$name.prg" -- "$out/$name.lower.bas" >/dev/null &&
       [ -s "$out/$name.prg" ]; then
      # keep an existing disk so saved files survive a rebuild
      if [ -f "$disk" ]; then
        c1541 -attach "$disk" -delete "$short" >/dev/null 2>&1 || true
      else
        c1541 -format "$short,01" d64 "$disk" >/dev/null
      fi
      if c1541 -attach "$disk" -write "$out/$name.prg" "$short" >/dev/null; then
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
echo "Built $ok tool(s) into build/"
# a web page for every disk in build/, and build/index.html to choose from
if command -v python3 >/dev/null; then
  python3 ../web/build.py tools || failed="$failed web-pages"
else
  echo "skipping the web pages (needs python3)" >&2
fi
if [ -n "$failed" ]; then
  echo "FAILED:$failed" >&2
  exit 1
fi
