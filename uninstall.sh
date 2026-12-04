#!/bin/bash
# Restore the GunCon3 files backed up by install.sh. Run as root.
set -e

BACKUP=/userdata/system/guncon3-backup

if [ "$(id -u)" != "0" ]; then
    echo "Run as root." >&2
    exit 1
fi
if [ ! -d "$BACKUP" ]; then
    echo "No backup found in $BACKUP" >&2
    exit 1
fi

for f in batocera-guncon3-calibrator batocera-guncon3-calibrator-daemon guncon3-add; do
    [ -f "$BACKUP/$f" ] && cp -p "$BACKUP/$f" /usr/bin/$f
done
[ -f "$BACKUP/99-guncon3.rules" ] && cp -p "$BACKUP/99-guncon3.rules" /etc/udev/rules.d/99-guncon3.rules
udevadm control --reload-rules || true
pkill -f /usr/bin/batocera-guncon3-calibrator 2>/dev/null || true

if command -v batocera-save-overlay >/dev/null 2>&1; then
    batocera-save-overlay
fi

echo "Original files restored. Unplug the GunCon3 and plug it back in (or reboot)."
