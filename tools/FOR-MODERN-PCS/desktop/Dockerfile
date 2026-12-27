FROM node:22-trixie-slim AS node-base
FROM docker.io/library/debian:trixie-slim

# BROWSER is one of netsurf-gtk, epiphany-browser (GNOME Web) or firefox-esr.
ARG BROWSER=netsurf-gtk

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates tini ncat curl git gnupg \
      tigervnc-standalone-server tigervnc-tools \
      openbox tint2 dbus-x11 xterm x11-xserver-utils \
      pulseaudio pulseaudio-utils libasound2-plugins mpv \
      pcmanfm mousepad bc libglib2.0-bin desktop-file-utils xdg-utils \
      fonts-dejavu-core fonts-terminus-otb xfonts-terminus \
      python3 python3-numpy python3-pil python3-pycryptodome \
      python3-tesserocr tesseract-ocr-eng xfonts-base \
      "$BROWSER" \
 && rm -rf /var/lib/apt/lists/* \
 && ln -s "$(command -v "${BROWSER%-gtk}" || command -v "$BROWSER")" /usr/local/bin/c64-browser

# EXTRA_PACKAGES from config.env, in a step of its own so changing it is quick
ARG EXTRA_PACKAGES=
RUN [ -z "$EXTRA_PACKAGES" ] || { apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $EXTRA_PACKAGES \
 && rm -rf /var/lib/apt/lists/*; }

# YouTube: Debian's yt-dlp is too old for it. The current one needs deno, which is not
# made for every processor; without it fewer videos work.
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends python3-venv \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m venv /opt/yt-dlp \
 && /opt/yt-dlp/bin/pip install --no-cache-dir "yt-dlp[default]" \
 && { /opt/yt-dlp/bin/pip install --no-cache-dir deno || echo "no deno for this processor"; } \
 && chmod -R a+rX /opt/yt-dlp

# GNOME Web, if it is installed: a font, icons and a style for the C64's screen
COPY --chmod=755 config/epiphany/ /etc/c64desk/epiphany/
RUN command -v epiphany-browser >/dev/null || exit 0; set -e; cd /etc/c64desk/epiphany \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends python3-fonttools librsvg2-common \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /etc/gtk-4.0 /etc/c64desk/home/.local/share/epiphany \
 && cp gtk4-settings.ini /etc/gtk-4.0/settings.ini \
 && cp fonts.conf /etc/fonts/local.conf \
 && cp epiphany.gschema.override /usr/share/glib-2.0/schemas/99_c64web.gschema.override \
 && ln -s "$PWD/user-stylesheet.css" "$PWD/user-javascript.js" /etc/c64desk/home/.local/share/epiphany/ \
 && python3 webfont.py /usr/share/fonts/c64web /usr/share/icons/C64 \
 && chmod -R a+rX /usr/share/fonts/c64web /usr/share/icons/C64 && fc-cache -f


COPY --from=node-base /usr/local/bin/node /usr/local/bin/node
COPY --from=node-base /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -sf /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

RUN curl -fsSLo /usr/share/keyrings/claude-desktop-archive-keyring.asc https://downloads.claude.ai/claude-desktop/key.asc
RUN echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | tee /etc/apt/sources.list.d/claude-desktop.list
RUN apt update &&  DEBIAN_FRONTEND=noninteractive apt-get install -y claude-desktop

COPY --chmod=755 config/openbox/ /etc/xdg/openbox/
COPY --chmod=755 config/tint2rc config/Xresources /etc/c64desk/
COPY --chmod=755 config/gtk-settings.ini /etc/gtk-3.0/settings.ini
COPY --chmod=755 config/themes/ /usr/share/themes/
COPY --chmod=755 config/asound.conf /etc/asound.conf
COPY --chmod=755 config/home/ /etc/c64desk/home/
COPY --chmod=755 config/youtube/mpv.conf config/youtube/input.conf /etc/mpv/
COPY --chmod=755 config/youtube/youtube config/youtube/yt-dlp /usr/local/bin/
COPY --chmod=755 config/portal/ /etc/c64desk/portal/
COPY --chmod=755 config/claude-desktop /usr/local/bin/
COPY --chmod=755 config/mousepad.gschema.override /usr/share/glib-2.0/schemas/99_c64.gschema.override
COPY --chmod=755 config/titlebuttons.py /opt/c64desk/
RUN glib-compile-schemas /usr/share/glib-2.0/schemas && python3 /opt/c64desk/titlebuttons.py
COPY --chmod=755 c64desk.py c64sid.py entrypoint.sh /opt/c64desk/

RUN apt-get update \
    && apt-get install -y --no-install-recommends sudo \
    && useradd -m -s /bin/bash "c64" \
    && usermod -aG sudo "c64" \
    && echo "c64 ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/c64" \
    && chmod 0440 "/etc/sudoers.d/c64" \
    && visudo -cf "/etc/sudoers.d/c64" \
    && rm -rf /var/lib/apt/lists/*

USER c64
WORKDIR /home/c64
EXPOSE 6464 5900
ENTRYPOINT ["tini", "-g", "--", "sh", "/opt/c64desk/entrypoint.sh"]
