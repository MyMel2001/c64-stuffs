#!/bin/sh
# Builds all the games and tools
set -e
CDPATH= cd -- "$(dirname "$0")"
status=0
./games/build.sh || status=1
./tools/build.sh || status=1
./demos/build.sh || status=1
exit $status
