# tigr_android_lpd

Bounded, read-only parsing of Android dynamic-partition metadata stored in a
`super` image. The module reports logical partition names and linear extents;
it never loads the complete image or creates a copy.

## Quick start

```tigr
from android_lpd import parse_metadata

metadata: list[int] = read_metadata_range()
report = parse_metadata(metadata)
print(report.partitions[0].name)
```

The caller supplies a bounded metadata range obtained from `tigr_fs` or a
platform file adapter. See [the format guide](android_lpd/docs/format.md).

## Scope

The parser validates geometry-independent metadata headers, table bounds,
partition attributes and linear/zero extents. It does not write images,
create device-mapper nodes or modify AVB data.
