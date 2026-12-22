# Quick start

## Inspect and unpack a raw super image (on disk)

```tigr
from android_lpd.files import lp_file_metadata, lp_file_unpack

m = lp_file_metadata("super.img", 0)        # slot 0, falls back to the backup copy
for p in m.partitions:
    print(p.name + " " + str(p.attributes))

names = lp_file_unpack("super.img", "out")  # writes out/<name>.img, 1 MiB at a time
```

A sparse `super.img` must be expanded first with `tigr_sparse_img`
(`sparse_file_to_raw`).

## Build a super image (on disk)

```tigr
from android_lpd import LpMakeSpec, LpPartitionSpec, LpGroupSpec
from android_lpd.files import lp_file_make

spec = LpMakeSpec(4 * 1048576)               # device_size
spec.metadata_max_size = 65536
spec.slot_count = 2
spec.groups = [LpGroupSpec("main", 3 * 1048576, 0)]
spec.partitions = [LpPartitionSpec("system", "main", 1572864, 1, "system.img"),
                   LpPartitionSpec("vendor", "main", 400000, 1, "vendor.img")]
lp_file_make(spec, "super.img")
```

## In memory

```tigr
from android_lpd import lp_make_image, lp_unpack, lp_load_metadata, lp_build_metadata, lp_plan

image = lp_make_image(spec, [system_bytes, vendor_bytes])
for part in lp_unpack(image, 0):
    print(part.name + " " + str(len(part.data)))
meta = lp_load_metadata(image, 0)
print(lp_build_metadata(meta) == lp_plan(spec).blob)   # True
```

`sha256(data)` and `sha256_hex(data)` are exported too.
