#!/bin/sh
# Tests for u-mfnakmal-cutest-cat-photo-contest-a8f65d39: size/dimensions, determinism, no personal info.
set -e
cd "$(dirname "$0")"
python3 - <<'PY'
import os, re, subprocess, sys, hashlib
from pathlib import Path
from PIL import Image
here = Path(".")
entry = here / "entry.png"
assert entry.exists(), "entry.png missing"
size = entry.stat().st_size
assert size <= 1048576, f"entry.png too big: {size}"
im = Image.open(entry)
assert im.size[0] <= 1024 and im.size[1] <= 1024, f"too large: {im.size}"
print(f"OK: entry.png {im.size} {size} bytes <= 1 MiB")
# determinism: two runs byte-identical, and equal to repo entry.png
for d in ("/tmp/img-out1", "/tmp/img-out2"):
    os.makedirs(d, exist_ok=True)
    env = dict(os.environ, MAKEFUN_OUTPUT_DIR=d)
    subprocess.run([sys.executable, "main.py"], check=True, env=env,
                   capture_output=True)
a = Path("/tmp/img-out1/entry.png").read_bytes()
b = Path("/tmp/img-out2/entry.png").read_bytes()
assert a == b, "two runs differ"
assert a == entry.read_bytes(), "run output != repo entry.png"
print("OK: two runs byte-identical, sha256", hashlib.sha256(a).hexdigest()[:16])
# no personal info in text deliverables (generic patterns only)
pats = [r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}",
        r"1[3-9]\d{9}",
        r"\b[13][a-km-zA-HJ-NP-Z1-9]{25,34}\b"]
bad = []
for f in here.iterdir():
    if f.suffix in (".py", ".md", ".sh", ".txt") and f.name != "test.sh":
        t = f.read_text(errors="ignore")
        for p in pats:
            if re.search(p, t):
                bad.append((f.name, p))
assert not bad, f"personal info found: {bad}"
print("OK: no personal info in text deliverables")
print("ALL TESTS PASSED")
PY
