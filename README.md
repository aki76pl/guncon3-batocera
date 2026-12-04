# GunCon3 for Batocera: 100% CPU fix

Fixed copy of the Batocera `guncon3` package
([`package/batocera/controllers/guns/guncon3`](https://github.com/batocera-linux/batocera.linux/tree/master/package/batocera/controllers/guns/guncon3),
taken from upstream commit `05e5cb75bf780fa3b0d663252c179091ed833145`), with an
install script for a running Batocera system.

## The problem

With a Namco GunCon3 connected, one CPU core stays at 100% the whole time.

The kernel module (`guncon3_dkms`) is not the cause; it is interrupt driven.
The cause is `batocera-guncon3-calibrator`, the Python script that udev starts
for every GunCon3:

- its main loop called the non-blocking `evdev` `read()` over and over with no
  sleep, so it spun even when the gun was idle;
- after the gun was unplugged it tried to reopen the device in a tight loop and
  appended a line to `/tmp/reconnect_error.log` (in RAM) on every pass.

## What changed

Only `package/guncon3/batocera-guncon3-calibrator` differs from upstream:

- waits for input with `select()`; the timeouts keep the 3 s calibration-button
  hold working while the gun is idle;
- forwards every queued event per pass instead of one;
- on unplug it exits and closes the virtual device (udev starts it again when
  the gun is plugged back in);
- drops events queued during calibration;
- fixes a `36767` → `32767` typo when the calibration range is reset.

Measured with a mocked device: 2.00 s of CPU per 2 s before, 0.00 s after.

All other files are unchanged and included so the whole package can be
reinstalled or rebuilt.

## Install on Batocera

Over SSH as `root`:

```sh
cd /userdata/system
wget -O guncon3-batocera.tar.gz https://github.com/aki76pl/guncon3-batocera/archive/refs/heads/main.tar.gz
tar xzf guncon3-batocera.tar.gz
cd guncon3-batocera-main
bash install.sh
```

Then unplug the GunCon3 and plug it back in (or reboot). Check with `top`
that `python` no longer uses a full core.

`install.sh` backs up the current files to `/userdata/system/guncon3-backup`,
installs the package files to `/usr/bin` and `/etc/udev/rules.d`, stops the old
calibrator and runs `batocera-save-overlay` so the change survives a reboot.

A Batocera system upgrade replaces the files with the upstream versions again;
run `install.sh` once more after upgrading if the fix is not upstream yet.

## Uninstall

```sh
bash uninstall.sh
```

restores the backed-up originals.

## Rebuilding Batocera with the fix

Copy `package/guncon3/*` over
`package/batocera/controllers/guns/guncon3/` in a batocera.linux checkout and
build as usual.

## Polski

Poprawka błędu, przez który przy podłączonym GunCon3 jeden rdzeń procesora jest
cały czas obciążony w 100%. Winny był skrypt `batocera-guncon3-calibrator`, który
odpytywał pistolet w pętli bez czekania. Instalacja: polecenia z sekcji
„Install on Batocera” przez SSH jako `root`, potem odłącz i podłącz pistolet.

## License

Files come from batocera.linux and are distributed under its terms
(LGPL-3.0-or-later, see `COPYING`). The kernel module itself is not included:
Batocera builds it from [pcnimdock/guncon3_dkms](https://github.com/pcnimdock/guncon3_dkms)
(GPL-2.0).
