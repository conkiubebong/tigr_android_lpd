# Android logical-partition (liblp) format

All integers are little-endian. A sector is 512 bytes.

## Super image layout

| Offset | Content |
| --- | --- |
| 0 | 4096 reserved bytes |
| 4096 | geometry block (4096 bytes, structure is 52 bytes) |
| 8192 | backup geometry block |
| 12288 + max * slot | primary metadata of `slot`, `max` = `metadata_max_size` |
| 12288 + max * slot_count + max * slot | backup metadata of `slot` |
| `first_logical_sector` * 512 | partition data (extents point here) |

`first_logical_sector` is `align(12288 + 2 * slot_count * max, alignment) / 512`
for lpmake-built images.

## Geometry (52 bytes)

`magic 0x616c4467` (u32), `struct_size` (u32, 52), `checksum` (32, SHA-256 of
the struct with the checksum zeroed), `metadata_max_size`, `metadata_slot_count`,
`logical_block_size` (u32 each).

## Metadata header (128 bytes, 256 with flags from minor version 2)

`magic 0x414C5030`, `major` u16 (10), `minor` u16 (0..2), `header_size` u32,
`header_checksum` (32, SHA-256 of the header with this field zeroed),
`tables_size` u32, `tables_checksum` (32, SHA-256 of the tables), then four
descriptors `{offset, num_entries, entry_size}` (u32 each) for partitions,
extents, groups, block devices. Offsets are relative to the end of the header.
A 256-byte header adds `flags` u32 and 124 reserved bytes.

| Table | Entry | Fields |
| --- | --- | --- |
| partitions | 52 | `name[36]`, `attributes`, `first_extent_index`, `num_extents`, `group_index` |
| extents | 24 | `num_sectors` u64, `target_type` u32 (0 LINEAR, 1 ZERO), `target_data` u64, `target_source` u32 |
| groups | 48 | `name[36]`, `flags`, `maximum_size` u64 |
| block devices | 64 | `first_logical_sector` u64, `alignment`, `alignment_offset`, `size` u64, `partition_name[36]`, `flags` |

Partition attributes: READONLY 1, SLOT_SUFFIXED 2, UPDATED 4, DISABLED 8.
LINEAR extents read `num_sectors` sectors from `target_data` of block device
`target_source` (only device 0, the super image itself, is supported); ZERO
extents read as zeros.

## Parsing rules

`lp_parse_metadata(data, check=True)` verifies magic, version (major 10, minor
<= 2), `header_size` (>= 128 and inside the data), both checksums, that every
table fits inside `tables_size` without arithmetic overflow, extent target
types, and that each partition's extent range and group index exist. Disabled
partitions are kept (unlike the strict `parse_metadata`). `lp_build_metadata`
writes tables in the order partitions, extents, groups, block devices, so a
parsed AOSP-built copy rebuilds byte for byte.

Loading from an image tries the primary copy and falls back to the backup copy
(and to the backup geometry) when a checksum fails.

## lpmake rules

`lp_plan` adds the `default` group first, rounds each partition up to
`logical_block_size`, places partitions one after another starting at
`first_logical_sector` (each start aligned to `partition_alignment`, which
defaults to `logical_block_size`; set it to `alignment` for AOSP-style 1 MiB
alignment), checks group maximum sizes, name length (1..35), duplicates and
that everything fits in `device_size`. Empty partitions get no extent. The same
metadata is written to every slot and its backup, padded with zeros to
`metadata_max_size`.
