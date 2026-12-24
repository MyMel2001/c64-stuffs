#!/bin/sh
# builds this tool and starts it in VICE; files you save stay on its disk
set -e
cd "$(dirname "$0")"
../build.sh bike-gears
command -v x64sc >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
x64sc -autostart "../build/bike-gears/bike-gears.d64:bike-gears"
