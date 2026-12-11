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
| CPU | Intel Core i5-12400F, 6 cores / 12 threads |
| RAM | 15.9 GB |
| Disk | C: 243.6 GB free of 1861.7 GB (single drive) |
| ComfyUI (main) | `C:\Users\user\Desktop\Core\Expert\ComfyUI_windows_portable_nvidia_cu126\ComfyUI_windows_portable\ComfyUI` (portable, cu126, `python_embeded`) |
| ComfyUI (dev) | `C:\Users\user\Desktop\노드 연구소\CU\ComfyUI` |
| ComfyUI commit / Python | TODO (`collect_specs.ps1 -CUI <main path>`) |

## Implications

- 12 GB with ~2 GB taken by the desktop: about 10 GB usable. Close browsers/Steam before runs.
- RAM 16 GB is the binding limit: A14B has two 14B experts, and fp8 offloading of both does not fit
  in 16 GB RAM. Phase 0 runs on Wan 2.2 TI2V-5B first (fits in 12 GB VRAM, no offloading).
- A14B is Phase 0b: GGUF Q4_K_M (~9 GB per expert) with a page file of at least 32 GB on C:.
- Probe runs add only activations of extra forward passes (no stored graph), so peak VRAM should match
  the baseline.
