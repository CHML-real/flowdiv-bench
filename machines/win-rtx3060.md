# win-rtx3060 (maintainer's Windows desktop)

Collected 2026-12-11.

| Item | Value |
|---|---|
| OS | Windows 11 (10.0.26200) — `wmic` not available |
| GPU | NVIDIA GeForce RTX 3060, 12 GB (12288 MiB), compute 8.6 |
| Driver | 610.88 (CUDA UMD 13.3) |
| CUDA toolkit | 12.6 (nvcc 12.6.85) |
| System Python | 3.13.7, torch 2.7.1+cu126, torchvision 0.22.1, triton-windows 3.2.0.post19, numpy 2.3.1 |
| Idle VRAM in use | ~2.1 GB (desktop apps) |
| CPU | TODO (`scripts/collect_specs.ps1`) |
| RAM | TODO — decides whether A14B fp8 offloading is viable |
| Disk free | TODO |
| ComfyUI | TODO — path, commit, embedded or venv Python |

## Implications

- 12 GB with ~2 GB taken by the desktop: about 10 GB usable. Close browsers/Steam before runs.
- Wan 2.2 A14B needs GGUF (Q4_K_M / Q5) or fp8 with block offloading; probe runs add only
  activations of extra forward passes (no stored graph), so peak VRAM should match the baseline.
