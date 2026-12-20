#!/bin/sh
# Builds all the games and tools
set -e
CDPATH= cd -- "$(dirname "$0")"
status=0
./games/build.sh || status=1
./tools/build.sh || status=1
# comix64 has its own build, which recreates its disk and would erase the files
# you made on it, so it only runs when there is no disk yet
if [ -f tools/comix64/build.py ] && [ ! -f tools/comix64/comix64.d64 ]; then
  python3 tools/comix64/build.py || status=1
fi
exit $status
