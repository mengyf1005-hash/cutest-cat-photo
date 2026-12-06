#!/bin/sh
# Checks for the cutest-cat entry (u-mfnakmal-cutest-cat-photo-contest-a8f65d39):
# image size and dimensions, repeatable output, and clean text files.
set -eu
cd "$(dirname "$0")"

python3 - <<'PYEOF'
import hashlib
import os
import re
import subprocess
import sys
from pathlib import Path
from PIL import Image

ROOT = Path.cwd()
PICTURE = ROOT / "entry.png"
ONE_MIB = 1024 * 1024
MAX_EDGE = 1024

def fail(message):
    print(f"FAIL: {message}", file=sys.stderr)
    raise SystemExit(1)

# --- the picture itself -------------------------------------------------
if not PICTURE.is_file():
    fail("entry.png is not present")

payload = PICTURE.read_bytes()
if len(payload) == 0:
    fail("entry.png is empty")
if len(payload) > ONE_MIB:
    fail(f"entry.png is {len(payload)} bytes, over the 1 MiB cap")

with Image.open(PICTURE) as shot:
    width, height = shot.size
if width > MAX_EDGE or height > MAX_EDGE:
    fail(f"entry.png is {width}x{height}, over the {MAX_EDGE}x{MAX_EDGE} cap")
print(f"pass: entry.png is {width}x{height}, {len(payload)} bytes (within 1 MiB)")

# --- the runner is repeatable -------------------------------------------
snapshots = []
for label in ("alpha", "beta"):
    scratch = Path(f"/tmp/cat-check-{label}")
    scratch.mkdir(parents=True, exist_ok=True)
    run_env = {**os.environ, "MAKEFUN_OUTPUT_DIR": str(scratch)}
    subprocess.run(
        [sys.executable, "main.py"],
        check=True,
        env=run_env,
        capture_output=True,
        text=True,
    )
    snapshots.append((scratch / "entry.png").read_bytes())

first, second = snapshots
if first != second:
    fail("the two runs produced different bytes")
if first != payload:
    fail("a run's output does not match the entry.png in this repo")
print(
    "pass: two runs agree byte-for-byte with each other and with entry.png "
    f"(sha256 {hashlib.sha256(first).hexdigest()})"
)

# --- text files carry no personal details -------------------------------
look_for = {
    "email": r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}",
    "phone": r"1[3-9][0-9]{9}",
    "wallet": r"\b[13][a-km-zA-HJ-NP-Z1-9]{25,34}\b",
}
offenders = []
for candidate in ROOT.iterdir():
    if candidate.suffix not in {".py", ".md", ".sh", ".txt"}:
        continue
    if candidate.name == "test.sh":
        continue
    body = candidate.read_text(errors="ignore")
    for label, pattern in look_for.items():
        if re.search(pattern, body):
            offenders.append(f"{candidate.name} ({label})")
if offenders:
    fail("personal details found in: " + ", ".join(offenders))
print("pass: no phone, email, or wallet patterns in the text files")

print("ALL CHECKS PASSED")
PYEOF
