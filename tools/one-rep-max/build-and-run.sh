#!/bin/sh
# builds this tool and starts it in VICE; files you save stay on its disk
set -e
cd "$(dirname "$0")"
../build.sh one-rep-max
command -v x64sc >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
x64sc -autostart "../build/one-rep-max/one-rep-max.d64:one-rep-max"
