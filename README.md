# GunCon3 for Batocera: 100% CPU fix and saved calibration

Fixed copy of the Batocera `guncon3` package
([`package/batocera/controllers/guns/guncon3`](https://github.com/batocera-linux/batocera.linux/tree/master/package/batocera/controllers/guns/guncon3),
taken from upstream commit `05e5cb75bf780fa3b0d663252c179091ed833145`), with an
install script for a running Batocera system.

## What's new

| Version | Date | Changes |
|---|---|---|
| [**v1.1.0**](https://github.com/aki76pl/guncon3-batocera/releases/tag/v1.1.0) (latest) | 2026-12-07 | Calibration is saved and restored on replug and reboot. Fix: a second calibration reused the shots of the first one. |
| [v1.0.1](https://github.com/aki76pl/guncon3-batocera/releases/tag/v1.0.1) | 2026-12-04 | Verbose comments removed; same code as merged into Batocera ([#17580](https://github.com/batocera-linux/batocera.linux/pull/17580)). |
| [v1.0.0](https://github.com/aki76pl/guncon3-batocera/releases/tag/v1.0.0) | 2026-12-04 | First release: calibrator no longer uses 100% CPU; clean exit on unplug; `install.sh` / `uninstall.sh`. |

Full details: [CHANGELOG.md](CHANGELOG.md) and
[releases](https://github.com/aki76pl/guncon3-batocera/releases).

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

The CPU fix was merged upstream in
[batocera-linux/batocera.linux#17580](https://github.com/batocera-linux/batocera.linux/pull/17580).

## Saved calibration

Not upstream (yet). After a calibration the result is written to
`/userdata/system/configs/guncon3/calibration.json`. When the gun is plugged
in again, or after a reboot, the calibrator reads that file and creates the
calibrated device with the saved range, so there is no need to calibrate every
time. Holding the calibration button for 3 s still recalibrates and overwrites
the file. A missing or broken file means the gun starts uncalibrated, as before.

Also fixed: a second calibration in the same session reused the shots of the
first one.

Limits:
- one calibration file for all GunCon3s: with two guns, the last one
  calibrated wins;
- recalibrate after moving the screen or the sensors;
- delete the file to go back to an uncalibrated start.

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

restores the backed-up originals. The saved calibration file is left in place.

## Rebuilding Batocera with the fix

Copy `package/guncon3/*` over
`package/batocera/controllers/guns/guncon3/` in a batocera.linux checkout and
build as usual.

## Polski

Poprawka błędu, przez który przy podłączonym GunCon3 jeden rdzeń procesora jest
cały czas obciążony w 100%. Winny był skrypt `batocera-guncon3-calibrator`, który
odpytywał pistolet w pętli bez czekania. Instalacja: polecenia z sekcji
„Install on Batocera” przez SSH jako `root`, potem odłącz i podłącz pistolet.

Kalibracja jest zapisywana w `/userdata/system/configs/guncon3/calibration.json`
i wczytywana przy każdym podłączeniu pistoletu, więc nie trzeba jej powtarzać.
Ponowna kalibracja (przytrzymanie przycisku przez 3 s) nadpisuje plik.

Zmiany w kolejnych wersjach:
- **v1.1.0** (2026-12-07): zapis kalibracji między uruchomieniami; poprawka
  ponownej kalibracji w tej samej sesji.
- **v1.0.1** (2026-12-04): usunięte komentarze, ten sam kod co w Batocerze.
- **v1.0.0** (2026-12-04): pierwsza wersja, poprawka 100% CPU, skrypty
  `install.sh` i `uninstall.sh`.

## License

Files come from batocera.linux and are distributed under its terms
(LGPL-3.0-or-later, see `COPYING`). The kernel module itself is not included:
Batocera builds it from [pcnimdock/guncon3_dkms](https://github.com/pcnimdock/guncon3_dkms)
(GPL-2.0).
