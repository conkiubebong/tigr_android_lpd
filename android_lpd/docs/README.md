# Documentation

- [Quick start](quick-start.md): inspect, unpack and build super images
- [Format and rules](format.md): geometry, header, tables, slot layout, lpmake placement

## API

In memory (`from android_lpd import ...`):

- `sha256`, `sha256_hex`, `Sha256`
- `lp_parse_geometry`, `lp_build_geometry`, `lp_geometry_block`, `lp_load_geometry`
- `lp_parse_metadata`, `lp_build_metadata`, `lp_load_metadata`, `lp_metadata_offset`, `lp_reserved_size`
- `lp_unpack`, `lp_extract_partition`
- `LpMakeSpec`, `LpPartitionSpec`, `LpGroupSpec`, `lp_plan`, `lp_make_image`
- `parse_metadata` (v0.1 strict reader, unchanged)

On disk (`from android_lpd.files import ...`, needs `tigr_fs`):

- `lp_file_geometry`, `lp_file_metadata`, `lp_file_unpack`, `lp_file_extract`, `lp_file_make`

All errors are `ValueError` with an `liblp:` / `lpmake:` / `lpunpack:` prefix.

## Replacing one partition

`lp_file_replace(super, name, image)` writes a new image for one partition of a raw super image, in place when it fits, otherwise in free space, and updates every metadata slot.
