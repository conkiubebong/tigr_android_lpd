# Module map

`parser.tg` implements the read-only subset of Android Open Source Project
`liblp` metadata needed by DaoMaiVM before launching a guest: the v10 header,
partition table, extent table, ASCII names, disabled attributes and linear or
zero targets.

The wire layout follows AOSP `fs_mgr/liblp/include/liblp/metadata_format.h`.
No AOSP source code is copied into this module; the implementation is a small
bounded reader over `list[int]`. Device-mapper, AVB, GPT discovery and file I/O
remain outside the module boundary.
