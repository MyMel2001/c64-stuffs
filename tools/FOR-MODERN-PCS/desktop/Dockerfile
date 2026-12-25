FROM docker.io/library/debian:trixie-slim

# Set BROWSER=firefox-esr for a full (and much heavier) browser.
ARG BROWSER=netsurf-gtk

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates tini ncat \
      tigervnc-standalone-server tigervnc-tools \
      openbox tint2 dbus-x11 xterm x11-xserver-utils \
      pcmanfm mousepad galculator fonts-dejavu-core \
      python3 python3-numpy python3-pil python3-pycryptodome \
      python3-tesserocr tesseract-ocr-eng xfonts-base \
      "$BROWSER" \
 && rm -rf /var/lib/apt/lists/* \
 && ln -s "$(command -v "${BROWSER%-gtk}" || command -v "$BROWSER")" /usr/local/bin/c64-browser \
 && useradd -m -s /bin/bash c64

COPY --chmod=755 config/openbox/ /etc/xdg/openbox/
COPY --chmod=755 config/tint2rc config/Xresources /etc/c64desk/
COPY --chmod=755 config/themes/ /usr/share/themes/
COPY --chmod=755 c64desk.py entrypoint.sh /opt/c64desk/

USER c64
WORKDIR /home/c64
EXPOSE 6464 5900
ENTRYPOINT ["tini", "-g", "--", "sh", "/opt/c64desk/entrypoint.sh"]
