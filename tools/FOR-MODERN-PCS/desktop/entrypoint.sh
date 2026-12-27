#!/bin/sh
# Runs inside the container: X/VNC server, desktop, and the ncat listener.
set -eu
: "${DESKTOP_PASSWORD:?set DESKTOP_PASSWORD (desktop.sh does this for you)}"
GEOMETRY=${GEOMETRY:-624x384}
export DISPLAY=:1 HOME=/home/c64

umask 077
RUN=$(mktemp -d)
printf '%s\n' "$DESKTOP_PASSWORD" | vncpasswd -f > "$RUN/passwd"
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

Xtigervnc :1 -geometry "$GEOMETRY" -depth 24 -rfbport 5900 -AlwaysShared \
  -SecurityTypes VncAuth -PasswordFile "$RUN/passwd" -desktop "C64 desktop" &
XPID=$!

n=0
until xset q >/dev/null 2>&1; do
  n=$((n + 1))
  [ "$n" -lt 100 ] || { echo "The X server did not start" >&2; exit 1; }
  sleep 0.1
done
xset s off

# Sound: programs play into "desktop", and c64sid.py records what comes out
export PULSE_SERVER="unix:$RUN/sound"
XDG_RUNTIME_DIR="$RUN" pulseaudio -n --daemonize=no --exit-idle-time=-1 --log-target=file:/tmp/sound.log --log-level=error \
  -L "module-null-sink sink_name=desktop rate=44100" \
  -L "module-native-protocol-unix socket=$RUN/sound auth-anonymous=1" &
cp -Rn /etc/c64desk/home/. "$HOME/" || true          # first run: settings that fit the C64
xsetroot -solid black
xrdb -merge /etc/c64desk/Xresources

# The desktop's own programs do not need to know the passwords.
(
  unset DESKTOP_PASSWORD C64_PASSWORD
  export GTK_THEME=C64 GTK_OVERLAY_SCROLLING=0 NO_AT_BRIDGE=1
  export ADW_DEBUG_COLOR_SCHEME=prefer-dark GTK_A11Y=none   # GNOME Web: ask sites for dark pages
  # Firefox: a container without capabilities cannot make the namespaces that its
  # sandbox wants, and tabs crash. The rest of the sandbox (seccomp) stays on.
  export MOZ_ASSUME_USER_NS=0
  # GNOME Web: the same limits stop its sandbox. It notices that under Podman and goes
  # on without, but under Docker it would stop with an error from "bwrap".
  export WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1
  # The question which program opens a link, in a size that fits the C64's screen
  export G_RESOURCE_OVERLAYS=/org/freedesktop/portal/desktop/gtk=/etc/c64desk/portal
  exec dbus-launch --exit-with-session openbox --startup "sh -c 'tint2 -c /etc/c64desk/tint2rc & xterm &'"
) &

# If ncat ever stops, start it again; if X stops, end so the container restarts.
echo "Telnet desktop listening on port 6464"
while kill -0 "$XPID" 2>/dev/null; do
  ncat -lk -p 6464 --max-conns "${MAX_CALLERS:-4}" \
    --exec "/usr/bin/python3 /opt/c64desk/c64desk.py" || true
  sleep 1
done
