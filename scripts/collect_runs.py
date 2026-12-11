"""Copy new Phase 0 results from work/output into runs/<machine>/ and check images.

Usage (from the repo root): work\\.venv\\Scripts\\python.exe scripts\\collect_runs.py [machine]
"""

from __future__ import annotations

import json
import shutil
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "work" / "output" / "flowdiv_phase0"
IMG = ROOT / "work" / "output" / "flowdiv"
MAX_MAPS_MB = 5


def main() -> None:
    machine = sys.argv[1] if len(sys.argv) > 1 else "win-rtx3060"
    dst_root = ROOT / "runs" / machine
    dst_root.mkdir(parents=True, exist_ok=True)

    for run in sorted(p for p in SRC.glob("*") if p.is_dir()):
        dst = dst_root / run.name
        if dst.exists():
            continue
        dst.mkdir()
        shutil.copy2(run / "summary.json", dst / "summary.json")
        maps = run / "maps.pt"
        if maps.exists() and maps.stat().st_size < MAX_MAPS_MB * 2**20:
            shutil.copy2(maps, dst / "maps.pt")
        print("copied", run.name)

    # Trajectory identity from digests: runs with the same initial noise are compared
    # with the earliest probe-off run of that group.
    runs = []
    for f in sorted(dst_root.glob("*/summary.json")):
        d = json.loads(f.read_text())
        if d.get("initial_digest") is not None:
            runs.append((f.parent.name, d))
    groups: dict[float, list] = {}
    for name, d in runs:
        groups.setdefault(d["initial_digest"], []).append((name, d))
    for members in groups.values():
        refs = [m for m in members if not m[1]["probe_enabled"]]
        if not refs:
            continue
        ref_name, ref = refs[0]
        for name, d in members:
            if name == ref_name:
                continue
            same = d["call_digests"] == ref["call_digests"]
            print(f"trajectory {name} vs {ref_name}: {'IDENTICAL' if same else 'DIFFERENT'}")

    images = sorted(IMG.glob("*.png"), key=lambda p: p.stat().st_mtime)
    arrays = {p.name: np.asarray(Image.open(p).convert("RGB"), dtype=np.int16) for p in images}
    pairs = []
    names = list(arrays)
    for i, a in enumerate(names):
        for b in names[i + 1 :]:
            xa, xb = arrays[a], arrays[b]
            if xa.shape != xb.shape:
                continue
            d = np.abs(xa - xb)
            pairs.append(
                {
                    "a": a,
                    "b": b,
                    "max_abs": int(d.max()),
                    "mean_abs": float(d.mean()),
                    "frac_pixels_changed": float((d.max(axis=-1) > 0).mean()),
                }
            )
    names_now = sorted(arrays)
    previous = sorted(dst_root.glob("image_checks_*.json"))
    if previous:
        last = json.loads(previous[-1].read_text())
        seen = sorted({p["a"] for p in last} | {p["b"] for p in last})
        if seen == names_now:
            pairs = []  # no new images since the last check; do not write a duplicate
    if pairs:
        (dst_root / f"image_checks_{time.strftime('%Y%m%d_%H%M%S')}.json").write_text(json.dumps(pairs, indent=2))
        for p in pairs:
            print("image", p)


if __name__ == "__main__":
    main()
