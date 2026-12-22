# tigr_android_lpd

Android dynamic partitions (`liblp`) in pure Tigr: parse and verify the
geometry and metadata of a `super` image, rebuild it byte for byte, unpack
logical partitions (lpunpack) and create super images (lpmake). No external
executables.

Install: `daomai install tigr_android_lpd` (import `android_lpd` or
`tigr_android_lpd`). The on-disk API (`android_lpd.files`) also needs
`tigr_fs` and `tigr_win32`.

## Quick start

```tigr
from android_lpd.files import lp_file_metadata, lp_file_unpack

m = lp_file_metadata("super.img", 0)
print(m.partitions[0].name)
lp_file_unpack("super.img", "out")      # out/<partition>.img
```

```tigr
from android_lpd import LpMakeSpec, LpPartitionSpec
from android_lpd.files import lp_file_make

spec = LpMakeSpec(4 * 1048576)
spec.partitions = [LpPartitionSpec("system", "", 1572864, 1, "system.img")]
lp_file_make(spec, "super.img")
```

See [quick start](android_lpd/docs/quick-start.md), the
[format guide](android_lpd/docs/format.md) and the
[module map](android_lpd/MODULE_MAP.md).

## Features

- SHA-256 (`sha256`, `Sha256`), no dependency.
- Geometry (primary 4096, backup 8192) and metadata (header 128/256 bytes, minor 0..2,
  partitions/extents/groups/block devices) with checksum and bounds checks;
  disabled partitions are kept; build gives the same bytes back.
- Primary/backup fallback for geometry and metadata, any slot.
- lpunpack: LINEAR and ZERO extents, in memory or file to file in 1 MiB pieces.
- lpmake: geometry + backup, every slot and backup padded to `metadata_max_size`,
  sequential aligned placement, group limits, exact `device_size` output.
- v0.1 `parse_metadata` is unchanged.

## Limits

Single block device (extents on other devices are refused); no sparse input
(use `tigr_sparse_img` first); no AVB/vbmeta, device-mapper or filesystem
handling; lpmake writes the same metadata to all slots (no A/B or virtual A/B
group suffix logic; name partitions yourself).

## Tests

`powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1`
