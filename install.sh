#!/bin/bash
# Install the fixed GunCon3 userspace files on a running Batocera system.
# Run as root (Batocera's default SSH user) from the repository folder:
#   bash install.sh
set -e

SRC="$(cd "$(dirname "$0")" && pwd)/package/guncon3"
BACKUP=/userdata/system/guncon3-backup

if [ "$(id -u)" != "0" ]; then
    echo "Run as root." >&2
    exit 1
fi

for f in batocera-guncon3-calibrator batocera-guncon3-calibrator-daemon guncon3-add 99-guncon3.rules; do
    [ -f "$SRC/$f" ] || { echo "Missing $SRC/$f" >&2; exit 1; }
done

# Back up the current files once, so uninstall.sh can restore them.
if [ ! -d "$BACKUP" ]; then
    mkdir -p "$BACKUP"
    for f in /usr/bin/batocera-guncon3-calibrator /usr/bin/batocera-guncon3-calibrator-daemon \
             /usr/bin/guncon3-add /etc/udev/rules.d/99-guncon3.rules; do
        [ -f "$f" ] && cp -p "$f" "$BACKUP/"
    done
    echo "Backup of original files: $BACKUP"
fi

install -m 0755 "$SRC/batocera-guncon3-calibrator"        /usr/bin/batocera-guncon3-calibrator
install -m 0755 "$SRC/batocera-guncon3-calibrator-daemon" /usr/bin/batocera-guncon3-calibrator-daemon
install -m 0755 "$SRC/guncon3-add"                        /usr/bin/guncon3-add
install -m 0644 "$SRC/99-guncon3.rules"                   /etc/udev/rules.d/99-guncon3.rules
udevadm control --reload-rules || true

# Stop the old calibrator (the one using 100% CPU). It is started again
# by udev when the gun is plugged in.
pkill -f /usr/bin/batocera-guncon3-calibrator 2>/dev/null || true

# /usr and /etc live in an overlay on Batocera: save it, or the changes
# are lost at the next reboot.
if command -v batocera-save-overlay >/dev/null 2>&1; then
    batocera-save-overlay
else
    echo "WARNING: batocera-save-overlay not found, changes may not survive a reboot." >&2
fi

echo "Done. Unplug the GunCon3 and plug it back in (or reboot)."
