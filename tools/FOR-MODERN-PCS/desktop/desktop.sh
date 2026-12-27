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
GEOMETRY=624x384            # desktop size; 624x384 is four C64 screens
BYTES_PER_SEC=2500          # drawing speed; lower it if the C64 falls behind
IDLE_MINUTES=30             # hang up after this long without a key; 0 = never
BROWSER=netsurf-gtk         # or epiphany-browser (GNOME Web), or firefox-esr (heavy)
CFG
fi
# also adds the setting to a config.env from before it existed
grep -q '^EXTRA_PACKAGES=' config.env || cat >> config.env <<'CFG'
EXTRA_PACKAGES=""           # more Debian packages, with spaces between: "nano htop gimp"
CFG
grep -q '^SOUND=' config.env || cat >> config.env <<'CFG'
SOUND=on                    # the desktop's sound on the C64's SID chip; or off, speech, music
C64_ADDRESS=""              # the C64's IP address, for sound. Podman needs it; Docker often finds it
C64_PASSWORD=""             # the C64 Ultimate's "Network Password", if you set one there
CFG
. ./config.env
if ! [[ $DESKTOP_PASSWORD =~ ^[A-Za-z0-9]{6,8}$ ]]; then
  echo "DESKTOP_PASSWORD in config.env must be 6 to 8 letters and digits" >&2; exit 1
fi
if ! [[ $C64_ADDRESS =~ ^[A-Za-z0-9.-]*$ ]]; then
  echo "C64_ADDRESS in config.env must be an IP address or a host name" >&2; exit 1
fi
for package in $EXTRA_PACKAGES; do
  if ! [[ $package =~ ^[a-z0-9][a-z0-9+.-]+$ ]]; then
    echo "EXTRA_PACKAGES in config.env: '$package' is not a package name" >&2; exit 1
  fi
done

# Docker if this user can use it, otherwise Podman. Set ENGINE to choose.
if [ -z "${ENGINE:-}" ]; then
  if docker info >/dev/null 2>&1; then ENGINE=docker
  elif command -v podman >/dev/null 2>&1; then ENGINE=podman
  else echo "Docker is not running, or you may not use it (try: sudo ENGINE=docker $0)" >&2; exit 1
  fi
fi

# The image remembers the settings it was built with, so "start" sees a change
# in them or in the files here
FILES=$(find Dockerfile entrypoint.sh ./*.py config -type f | LC_ALL=C sort | xargs cat | cksum)
OPTIONS="$BROWSER $EXTRA_PACKAGES $FILES"
build() {
  "$ENGINE" build --build-arg BROWSER="$BROWSER" --build-arg EXTRA_PACKAGES="$EXTRA_PACKAGES" \
    --label "c64desk.options=$OPTIONS" -t "$NAME" .
}
built_with() {
  "$ENGINE" image inspect --format '{{ index .Config.Labels "c64desk.options" }}' "$NAME" 2>/dev/null
}
# The least that "sudo" and "sudo apt install" work with inside the container
SUDO_NEEDS="--cap-add SETUID --cap-add SETGID --cap-add AUDIT_WRITE
  --cap-add CHOWN --cap-add DAC_OVERRIDE --cap-add FOWNER"
stop() { "$ENGINE" rm -f "$NAME" >/dev/null 2>&1 || true; }
start() {
  [ "$(built_with)" = "$OPTIONS" ] || build
  stop
  export DESKTOP_PASSWORD C64_PASSWORD                  # passed by name, to keep it out of "ps"
  "$ENGINE" run -d --name "$NAME" --hostname c64 --restart unless-stopped \
    -p "$PORT:6464" -p "127.0.0.1:$VNC_PORT:5900" \
    -e DESKTOP_PASSWORD -e C64_PASSWORD -e C64_ADDRESS="$C64_ADDRESS" -e SOUND="$SOUND" \
    -e GEOMETRY="$GEOMETRY" \
    -e BYTES_PER_SEC="$BYTES_PER_SEC" -e IDLE_MINUTES="$IDLE_MINUTES" \
    -v "$NAME-home:/home/c64" \
    --cap-drop ALL $SUDO_NEEDS \
    --memory 2g --pids-limit 512 --shm-size 256m \
    "$NAME" >/dev/null
  echo "Running with $ENGINE."
  echo "On the C64: connect UltimateTerm to this computer's address, port $PORT"
  echo "Password:   $DESKTOP_PASSWORD"
  if [ "$SOUND" != off ] && [ -z "$C64_ADDRESS" ] && [ "$ENGINE" != docker ]; then
    echo "For sound:  set C64_ADDRESS in config.env to the C64's IP address"
  fi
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
