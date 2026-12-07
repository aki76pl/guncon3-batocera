# Changelog

All notable changes to this package. Versions follow
[Semantic Versioning](https://semver.org/). Each version has a tag and a
[GitHub release](https://github.com/aki76pl/guncon3-batocera/releases).

To install a given version, download its archive from the release page (or
`https://github.com/aki76pl/guncon3-batocera/archive/refs/tags/vX.Y.Z.tar.gz`)
and run `bash install.sh` from it.

## [1.1.0] - 2026-12-07

### Added
- Calibration is saved to `/userdata/system/configs/guncon3/calibration.json`
  and loaded every time the gun is plugged in or the system boots, so the gun
  no longer needs to be calibrated each time. Recalibrating (hold the
  calibration button for 3 s) overwrites the file. A missing or broken file
  means an uncalibrated start, as before.

### Fixed
- A second calibration without unplugging the gun reused the shots of the
  first one.

### Known limits
- One calibration file is shared by all GunCon3s: with two guns, the last one
  calibrated wins.

## [1.0.1] - 2026-12-04

### Changed
- Removed explanatory comments from the calibrator, as requested in the
  upstream review. No change in behaviour. This is the version merged into
  Batocera in
  [batocera-linux/batocera.linux#17580](https://github.com/batocera-linux/batocera.linux/pull/17580).

## [1.0.0] - 2026-12-04

First release: copy of Batocera's `guncon3` package (upstream commit
`05e5cb75bf780fa3b0d663252c179091ed833145`) with `install.sh` and
`uninstall.sh` for a running Batocera system.

### Fixed
- `batocera-guncon3-calibrator` no longer keeps one CPU core at 100%: it
  waits for input with `select()` instead of spinning on non-blocking reads.
- After the gun is unplugged the calibrator exits instead of looping on
  reopening the device and filling `/tmp/reconnect_error.log`.
- All queued events are forwarded on each pass instead of one.
- Events queued during calibration are dropped.
- `36767` → `32767` typo when resetting the calibration range.

[1.1.0]: https://github.com/aki76pl/guncon3-batocera/compare/v1.0.1...v1.1.0
[1.0.1]: https://github.com/aki76pl/guncon3-batocera/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/aki76pl/guncon3-batocera/releases/tag/v1.0.0
