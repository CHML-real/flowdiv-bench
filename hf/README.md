---
license: cc-by-4.0
pretty_name: flowdiv bench — Jacobian trace and sensitivity of flow-matching denoisers
tags:
  - diffusion
  - flow-matching
  - video-generation
  - jacobian
  - hutchinson
  - comfyui
size_categories:
  - n<1K
---

# flowdiv bench results

Measurements made with [flowdiv](https://pypi.org/project/flowdiv/) 0.1.0
([GitHub](https://github.com/CHML-real/flowdiv)) on real flow-matching models running in ComfyUI.
flowdiv estimates the trace, Frobenius norm and diagonal of `J = d x0_hat / d x` with
forward passes only (Hutchinson probes, finite differences), each with its standard error.

## Contents

| Path | Contents |
|---|---|
| `runs/win-rtx3060/<run>/summary.json` | One sampling run: config, sigmas, latent shape, noise seed, per-call digests, self-checks, timing, peak memory, and every measurement (trace, sensitivity, standard errors). |
| `runs/win-rtx3060/<run>/maps.pt` | Pooled sensitivity maps (`torch.load`), keyed `call<i>_eta<eta>`. |
| `runs/win-rtx3060/image_check*.json` | Pairwise pixel differences between saved images (Z-Image runs). |
| `analysis/` | Readings of the runs, one file per model. |
| `machines/` | Hardware and software of the machine. |
| `workflows/` | ComfyUI API workflows used for the runs. |
| `plans/` | Run plans and pass criteria. |

## Models and setup

| Model | Precision | Latent | Schedule |
|---|---|---|---|
| Z-Image Turbo | bf16 | (1, 16, 128, 128) | res_multistep, 8 steps, CFG 1, shift 3 |
| Wan 2.2 TI2V-5B | fp16 | (1, 48, 9, 30, 52) — 832x480, 33 frames | uni_pc, 20 steps, CFG 5, shift 8 |

Machine: RTX 3060 12 GB, i5-12400F, 16 GB RAM, Windows 11, torch 2.14.1+cu130, ComfyUI 0.48.0.

## Main findings

- Probing leaves the sampling trajectory bit-identical (equal float64 digests of every model
  output with probing on and off; identical saved images).
- `Tr J` is stable across a 10x range of the finite-difference step and has 0.2–4 % relative
  standard error with 8 probes. `Tr J / D` rises smoothly as noise falls
  (Z-Image 0.17 → 0.32 for sigma 0.9 → 0.3; Wan 5B 0.020 → 0.097 for sigma 0.95 → 0.47).
- `‖J‖_F^2` from finite differences is scale-dependent. Squared differences are inflated by
  low-precision rounding; the cross estimator removes part of it, and the remainder still falls
  roughly like `h^(-1/2)` on Wan 5B. Compare sensitivity only at equal `eta`.

Run names: `zi_*` are Z-Image, `w5_*` are Wan 2.2 5B. `zi_base5_20261211_160928` is a probe-on
run despite its name (see `analysis/`). Early Z-Image rounds used a randomized noise seed and are
kept as recorded.

## Citation

```
@software{flowdiv,
  author = {Lee, Chaemun},
  title  = {flowdiv: forward-only divergence and sensitivity estimators for flow-matching models},
  year   = {2026},
  url    = {https://github.com/CHML-real/flowdiv}
}
```
