"""Verify the SHA-256 manifest of the distributed reproducibility materials."""
from pathlib import Path
import hashlib

root = Path(__file__).resolve().parent.parent
for line in (root / "checksums.txt").read_text(encoding="utf-8").splitlines():
    digest, name = line.split("  ", 1)
    path = root / name
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        raise SystemExit(f"Checksum mismatch: {name}")
print("All distributed files match the SHA-256 manifest.")
