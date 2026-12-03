#!/usr/bin/env python3
"""Classify a disc or executable by its header.

Reads a few kilobytes at known offsets. Does not extract files and does not
upload anything.
"""

from __future__ import annotations

import sys
from pathlib import Path

XDVDFS_MAGIC = b"MICROSOFT*XBOX*MEDIA"
# xemu's documented redump video-partition skip, in bytes.
XBOX_REDUMP_SKIP = 387 * 1024 * 1024
GC_MAGIC = 0xC2339F3D
WII_MAGIC = 0x5D1C9EA3


def _read_at(path: Path, offset: int, size: int) -> bytes:
    with path.open("rb") as handle:
        handle.seek(offset)
        return handle.read(size)


def classify(path: Path) -> str:
    size = path.stat().st_size
    head = _read_at(path, 0, 0x9000)
    if head[:4] == b"XBEH":
        return "xbox-xbe"
    if head[:4] == b"\x7fELF":
        return "elf"
    if head[:4] == b"RVZ\x01":
        return "gamecube-rvz"
    if len(head) >= 0x20:
        disc_magic = int.from_bytes(head[0x1C:0x20], "big")
        if disc_magic == GC_MAGIC:
            return "gamecube-iso"
        if disc_magic == WII_MAGIC:
            return "wii-iso"
    window = head
    if len(window) < 0x11000 and size >= 0x10000:
        window = _read_at(path, 0, 0x11000)
    if XDVDFS_MAGIC in window:
        return "xbox-xdvdfs"
    if size > XBOX_REDUMP_SKIP + 0x10020:
        redump = _read_at(path, XBOX_REDUMP_SKIP + 0x10000, 32)
        if redump.startswith(XDVDFS_MAGIC):
            return "xbox-redump-xdvdfs"
    if len(head) >= 0x8006 and head[0x8001:0x8006] == b"CD001":
        if b"PLAYSTATION" in head[:0x8000]:
            return "ps2-iso9660"
        return "iso9660"
    return "unknown"


def self_test() -> int:
    samples = Path("/tmp/ff-identify-samples")
    samples.mkdir(parents=True, exist_ok=True)
    cases = {
        "xbox.xbe": (b"XBEH" + b"\x00" * 32, "xbox-xbe"),
        "game.elf": (b"\x7fELF" + b"\x00" * 32, "elf"),
        "game.rvz": (b"RVZ\x01" + b"\x00" * 32, "gamecube-rvz"),
        "game.iso": (b"\x00" * 0x10000 + XDVDFS_MAGIC, "xbox-xdvdfs"),
    }
    failed = 0
    for name, (blob, expected) in cases.items():
        path = samples / name
        path.write_bytes(blob)
        got = classify(path)
        if got != expected:
            print(f"FAIL {name}: {got} != {expected}", file=sys.stderr)
            failed += 1
    gc = bytearray(0x20)
    gc[0x1C:0x20] = GC_MAGIC.to_bytes(4, "big")
    path = samples / "gc.iso"
    path.write_bytes(gc)
    if classify(path) != "gamecube-iso":
        print("FAIL gc.iso", file=sys.stderr)
        failed += 1
    ps2 = bytearray(0x9000)
    ps2[0:11] = b"PLAYSTATION"
    ps2[0x8001:0x8006] = b"CD001"
    path = samples / "ps2.iso"
    path.write_bytes(ps2)
    if classify(path) != "ps2-iso9660":
        print("FAIL ps2.iso", file=sys.stderr)
        failed += 1
    if failed:
        return 1
    print("identify_image self-test ok")
    return 0


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("usage: identify_image.py <image>...", file=sys.stderr)
        return 2
    if argv[1] == "--self-test":
        return self_test()
    for arg in argv[1:]:
        path = Path(arg)
        blob = _read_at(path, 0, 16)
        print(f"{path}\t{path.stat().st_size}\t{classify(path)}\t{blob.hex()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
