#!/bin/sh
# Lets the user who is logged in at this computer use /dev/uinput, so that
# c64remote.py works in text consoles and on Wayland.
#   sudo sh setup-uinput.sh           set it up
#   sudo sh setup-uinput.sh remove    undo it
set -e
rules=/etc/udev/rules.d/60-c64-airmouse.rules
module=/etc/modules-load.d/c64-airmouse.conf

if [ "$(id -u)" != 0 ]; then
    echo "Run this with sudo: sudo sh $0" >&2
    exit 1
fi
case "$1" in
    "")
        echo 'KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"' > "$rules"
        echo uinput > "$module"
        udevadm control --reload
        modprobe uinput
        udevadm trigger --settle /dev/uinput
        echo "Done. Now start c64remote.py again."
        ;;
    remove)
        rm -f "$rules" "$module"
        udevadm control --reload
        if [ -e /dev/uinput ]; then
            setfacl -b /dev/uinput 2>/dev/null || true
        fi
        echo "Removed. It is fully gone after a restart."
        ;;
    *)
        echo "Usage: sudo sh $0 [remove]" >&2
        exit 1
        ;;
esac
