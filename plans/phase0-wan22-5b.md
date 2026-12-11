# Phase 0 — Wan 2.2 TI2V-5B (win-rtx3060)

Goal: check that probing (1) leaves the trajectory unchanged, (2) does not raise peak VRAM,
(3) gives a stable sensitivity estimate across eta. 5B first because it fits in 12 GB VRAM
without offloading, so timing and VRAM numbers are clean.

## Fixed settings

- ComfyUI: portable cu126 install (see `machines/win-rtx3060.md`). Close browsers/Steam first.
- Model: Wan 2.2 TI2V-5B (fp16 or fp8_scaled — record which in `run_name`), Wan2.2-VAE, umt5 fp8 text encoder.
- Text-to-video, 832x480 (multiple of 32), 33 frames (9 latent frames), seed 42, fixed prompt.
- Sampler: euler, simple scheduler, 20 steps, CFG 5.0.
- Node inputs: `model_tag = wan22_ti2v_5b`, `cfg = 5.0`, `distilled = False`.
  CFG > 1 means outputs are CFG-mixed: the gate reports sensitivity / trace / diag only. This is expected.

## Run order

| # | run_name | probe_enabled | etas | num_probes | max_measurements | Checks |
|---|---|---|---|---|---|---|
| 1 | 5b_base | False | – | – | – | time, peak VRAM reference |
| 2 | 5b_eta | True | 0.003,0.01,0.03 | 8 | 1 | video identical to #1; eta agreement |
| 3 | 5b_n32 | True | 0.01 | 32 | 1 | relative SEM of sensitivity_total |
| 4 | 5b_sig | True | 0.01 | 8 | 6 | per-sigma profile (sigma_min 0.3, sigma_max 0.95) |

If #1 runs out of VRAM: 25 frames, then 640x384. Put the change in `run_name`.

## Pass criteria

- #2 output identical to #1 (same seed, compare the saved videos frame by frame).
- Peak VRAM of #2 within +5 % of #1.
- `sensitivity_total` at eta 0.003 / 0.01 / 0.03 agree within 2 SEM.
- #3 relative SEM < 10 %.

## Cost estimate

Each measurement costs `num_probes x len(etas)` extra model calls (x2 with CFG, since the probe
wraps the CFG-combined model call). #2 adds 24 calls to a 20-step run.
