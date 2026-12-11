# Phase 0b — Wan 2.2 A14B T2V + Lightning (win-rtx3060)

Run after Phase 0 (5B) passes. Needs GGUF Q4_K_M experts and a page file of at least 32 GB.

Goal: check that probing (1) leaves the trajectory unchanged, (2) does not raise peak VRAM,
(3) gives a stable sensitivity estimate across eta, before any interpretation work.

## Fixed settings

- Model: Wan 2.2 T2V A14B, high + low noise experts (GGUF Q4_K_M or fp8 + offload — record which in `run_name`).
- LoRA: Lightning / lightx2v 4-step, CFG 1.0, `distilled = True`.
- 832x480, 33 frames (9 latent frames), seed 42, fixed prompt (`prompts.txt`, one line).
- Node: `FlowDivPhase0Probe` between the sampler node and SamplerCustom(Advanced).

## Run order

| # | run_name | probe_enabled | etas | num_probes | max_measurements | Checks |
|---|---|---|---|---|---|---|
| 1 | base | False | – | – | – | time, peak VRAM reference |
| 2 | p_eta | True | 0.003,0.01,0.03 | 8 | 1 | video identical to #1; eta agreement |
| 3 | p_n32 | True | 0.01 | 32 | 1 | relative SEM of sensitivity_total |
| 4 | p_all | True | 0.01 | 8 | 4 | per-sigma profile (sigma_min 0.3, sigma_max 0.95) |

If #1 does not fit in VRAM: drop to 25 frames, then 640x384. Record the change in `run_name`.

## Pass criteria

- #2 output frames bit-identical (or max abs diff < 1e-3 after decode) to #1.
- Peak VRAM of #2 within +5 % of #1.
- `sensitivity_total` at eta 0.003 / 0.01 / 0.03 agree within 2 SEM.
- #3 relative SEM < 10 %.
