#!/bin/sh
# builds this tool and starts it in VICE; files you save stay on its disk
set -e
cd "$(dirname "$0")"
../build.sh ideal-weight
command -v x64sc >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
x64sc -autostart "../build/ideal-weight/ideal-weight.d64:ideal-weight"
