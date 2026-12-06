#!/usr/bin/env python3
"""u-mfnakmal-cutest-cat-photo-contest-a8f65d39: write the entry image to the output directory.

Deterministic: copies the finished 1024x1024 image held in this repo to
<output>/entry.png with no network, no randomness and no re-encoding,
so two runs write byte-identical files.
"""
import os
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "entry.png"
NAME = "entry.png"


def main() -> None:
    out_dir = Path(os.environ.get("MAKEFUN_OUTPUT_DIR", "/output"))
    out_dir.mkdir(parents=True, exist_ok=True)
    dest = out_dir / NAME
    shutil.copyfile(SRC, dest)
    print(f"wrote {dest} ({dest.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
