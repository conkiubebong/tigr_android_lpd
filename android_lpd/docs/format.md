# Android logical-partition metadata

`parse_metadata` accepts one bounded metadata copy from an Android `super`
image. The caller is responsible for finding the copy from the geometry record
and for reading it in chunks. The parser validates the liblp header, table
descriptors, partition names, attributes and extent ranges.

Linear extents expose a sector count and physical target sector. Zero extents
are represented but never read from the source image. Disabled partitions and
unknown extent types are rejected so a launcher cannot silently map the wrong
guest storage.

The module is deliberately read-only. It does not implement device-mapper,
AVB, filesystem mounting, image extraction or image mutation.
