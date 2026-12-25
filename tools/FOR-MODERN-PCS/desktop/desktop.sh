#!/usr/bin/env bash
# desktop.sh - a desktop in a container that a Commodore 64 can use over telnet.
#
#   ./desktop.sh start      build the image if needed, then start (or restart)
#   ./desktop.sh stop       stop it; files in the desktop's home folder are kept
#   ./desktop.sh rebuild    build the image again, then start
#   ./desktop.sh logs       follow the log
#   ./desktop.sh password   show the password
set -euo pipefail
cd "$(dirname "$0")"
umask 077
NAME=c64-desktop

if [ ! -f config.env ]; then
  # No letters or digits that look alike on a C64. VNC uses 8 characters at most.
  pw=$(LC_ALL=C tr -dc 'abcdefghjkmnpqrstuvwxyz23456789' < <(head -c 4096 /dev/urandom)) || true
  cat > config.env <<CFG
DESKTOP_PASSWORD=${pw:0:8}   # for telnet and VNC, 8 characters at most
PORT=6464                   # telnet port the C64 connects to
VNC_PORT=5964               # VNC, on this computer only (127.0.0.1)
GEOMETRY=624x384            # desktop size; 624x384 fits the C64's screen exactly
BYTES_PER_SEC=2500          # drawing speed; lower it if the C64 falls behind
IDLE_MINUTES=30             # hang up after this long without a key; 0 = never
BROWSER=netsurf-gtk         # or firefox-esr (heavy). Run "rebuild" after changing it
CFG
fi
. ./config.env
if ! [[ $DESKTOP_PASSWORD =~ ^[A-Za-z0-9]{6,8}$ ]]; then
  echo "DESKTOP_PASSWORD in config.env must be 6 to 8 letters and digits" >&2; exit 1
fi

# Docker if this user can use it, otherwise Podman. Set ENGINE to choose.
if [ -z "${ENGINE:-}" ]; then
  if docker info >/dev/null 2>&1; then ENGINE=docker
  elif command -v podman >/dev/null 2>&1; then ENGINE=podman
  else echo "Docker is not running, or you may not use it (try: sudo ENGINE=docker $0)" >&2; exit 1
  fi
fi

build() { "$ENGINE" build --build-arg BROWSER="$BROWSER" -t "$NAME" .; }
stop() { "$ENGINE" rm -f "$NAME" >/dev/null 2>&1 || true; }
start() {
  "$ENGINE" image inspect "$NAME" >/dev/null 2>&1 || build
  stop
  export DESKTOP_PASSWORD                      # passed by name, to keep it out of "ps"
  "$ENGINE" run -d --name "$NAME" --hostname c64 --restart unless-stopped \
    -p "$PORT:6464" -p "127.0.0.1:$VNC_PORT:5900" \
    -e DESKTOP_PASSWORD -e GEOMETRY="$GEOMETRY" \
    -e BYTES_PER_SEC="$BYTES_PER_SEC" -e IDLE_MINUTES="$IDLE_MINUTES" \
    -v "$NAME-home:/home/c64" \
    --cap-drop ALL --security-opt no-new-privileges \
    --memory 2g --pids-limit 512 --shm-size 256m \
    "$NAME" >/dev/null
  echo "Running with $ENGINE."
  echo "On the C64: connect UltimateTerm to this computer's address, port $PORT"
  echo "Password:   $DESKTOP_PASSWORD"
  echo "To watch:   point a VNC viewer at 127.0.0.1:$VNC_PORT"
}

case "${1:-start}" in
  start)    start ;;
  stop)     stop ;;
  rebuild)  build; start ;;
  logs)     "$ENGINE" logs -f "$NAME" ;;
  password) echo "$DESKTOP_PASSWORD" ;;
  *)        sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 1 ;;
esac
