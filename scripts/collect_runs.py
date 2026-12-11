"""Copy new Phase 0 results from work/output into runs/<machine>/ and check images.

Usage (from the repo root): work\\.venv\\Scripts\\python.exe scripts\\collect_runs.py [machine]
"""

from __future__ import annotations

import json
import shutil
import sys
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

    images = sorted(IMG.glob("*.png"), key=lambda p: p.stat().st_mtime)
    if len(images) >= 2:
        a, b = images[-2], images[-1]
        xa = np.asarray(Image.open(a).convert("RGB"), dtype=np.int16)
        xb = np.asarray(Image.open(b).convert("RGB"), dtype=np.int16)
        diff = int(np.abs(xa - xb).max()) if xa.shape == xb.shape else None
        check = {
            "a": a.name,
            "b": b.name,
            "same_shape": xa.shape == xb.shape,
            "max_abs_diff_0_255": diff,
            "identical": diff == 0,
        }
        (dst_root / f"image_check_{a.stem}_{b.stem}.json").write_text(
            json.dumps(check, indent=2)
        )
        print("image check:", check)


if __name__ == "__main__":
    main()
