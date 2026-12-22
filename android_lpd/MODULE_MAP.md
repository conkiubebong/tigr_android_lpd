# Module map

Pure Tigr implementation of Android `liblp` (dynamic partitions), covering what
`lpdump`, `lpunpack` and `lpmake` do on a raw `super` image. The wire layout
follows AOSP `fs_mgr/liblp/include/liblp/metadata_format.h`; no AOSP source is
copied (see `LICENSE-UPSTREAM`).

| File | Role |
| --- | --- |
| `parser.tg` | v0.1 bounded read-only reader `parse_metadata` (strict: rejects disabled partitions). Unchanged. |
| `sha256.tg` | SHA-256 (`sha256`, `sha256_hex`, incremental `Sha256`). |
| `lp.tg` | Geometry, header and tables: lenient parse with checksum and bounds checks, byte-exact build, slot offsets, in-memory image loaders. |
| `unpack.tg` | lpunpack in memory: `lp_unpack`, `lp_extract_partition`. |
| `make.tg` | lpmake planning and in-memory image build: `LpMakeSpec`, `lp_plan`, `lp_make_image`. |
| `files.tg` | On-disk API over `tigr_fs` (piece-wise, never loads the whole image): `lp_file_metadata`, `lp_file_unpack`, `lp_file_extract`, `lp_file_make`. |

Dependencies: none for the in-memory API; `android_lpd.files` imports
`tigrfs_windows` (module `tigr_fs`, which needs `tigr_win32`). Device-mapper,
AVB signing and sparse decoding stay outside (use `tigr_sparse_img` to turn a
sparse `super.img` into raw first).
