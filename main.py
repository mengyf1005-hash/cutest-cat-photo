#!/usr/bin/env python3
"""Cutest Cat Photo Contest (u-mfnakmal-cutest-cat-photo-contest-a8f65d39).

Places the finished entry image into the make.fun output directory.

The image is already complete in this repo as entry.png (1024x1024,
under 1 MiB). This script does nothing but copy those exact bytes to
<output>/entry.png:

* no network access
* no randomness
* no re-encoding or resizing

so every run produces a byte-identical result.
"""
import os
import shutil
from pathlib import Path

BASE = Path(__file__).resolve().parent
SOURCE = BASE / "entry.png"
FILENAME = "entry.png"


MAX_BYTES = 1_048_576  # 1 MiB


def run() -> None:
    if not SOURCE.is_file():
        raise SystemExit(f"missing source image: {SOURCE}")
    size = SOURCE.stat().st_size
    if size == 0:
        raise SystemExit(f"source image is empty: {SOURCE}")
    if size > MAX_BYTES:
        raise SystemExit(
            f"source image too large: {size} bytes > {MAX_BYTES}"
        )
    output = Path(os.environ.get("MAKEFUN_OUTPUT_DIR", "/output"))
    output.mkdir(parents=True, exist_ok=True)
    target = output / FILENAME
    shutil.copyfile(SOURCE, target)
    copied = target.stat().st_size
    if copied != size:
        raise SystemExit(
            f"copy size mismatch: copied {copied} bytes, source {size}"
        )
    print(f"wrote {target} ({copied} bytes)")


if __name__ == "__main__":
    run()
