# Phase 0-lite — Z-Image Turbo (win-rtx3060)

A cheap first check before Wan 5B: Z-Image Turbo is a flow model (`model_type FLOW`, Lumina2),
distilled to 8 steps, CFG 1. One image takes ~37 s on the RTX 3060 (cu130), so the whole matrix
runs in minutes. Latents are 4D (B, C, H, W); flowdiv handles them (pool over H, W).

Workflow: `workflows/zimage_turbo_phase0_api.json` (API format; drag into ComfyUI or queue via API).
Original sampler path `KSampler` is replaced by
`RandomNoise + BasicGuider + KSamplerSelect -> FlowDivPhase0Probe -> SamplerCustomAdvanced`
with the same settings (seed 42, res_multistep, simple, 8 steps, shift 3, no negative prompt since CFG 1).

| # | run_name | probe_enabled | etas | num_probes | max_measurements |
|---|---|---|---|---|---|
| 1 | zi_base | False | – | – | – |
| 2 | zi_eta | True | 0.003,0.01,0.03 | 8 | 1 |
| 3 | zi_n32 | True | 0.01 | 32 | 1 |
| 4 | zi_sig | True | 0.01 | 8 | 6 |

Pass criteria as in `phase0-wan22-5b.md`: #2 image identical to #1, peak VRAM within +5 %,
sensitivity agrees across eta within 2 SEM, #3 relative SEM < 10 %.

## Round 2 (after `flowdiv_bench.bat update`)

Round 1 result: trace stable, sensitivity noise-dominated, images differ (see `analysis/`).
ComfyUI only re-executes when an input changes, so every run needs a new `run_name`.

| # | run_name | probe_enabled | etas | Checks |
|---|---|---|---|---|
| 5 | zi_base2 | False | – | call_digests vs #6: determinism without probing |
| 6 | zi_base3 | False | – | |
| 7 | zi_eta2 | True | 0.01,0.03,0.1 | digests vs #5/#6 up to the measured call; self_checks; S(h) fit |

Reading: if #5 and #6 digests already differ, the GPU run is nondeterministic and image identity
must be judged against that spread. If #5 = #6 but #7 differs only after the measured call,
probing leaks (check `self_checks.output_mutated_max_abs`).

## Round 5 — cross sensitivity (flowdiv `sensitivity_method = cross`)

One run, RandomNoise fixed: `zi_cross`, probe on, etas 0.003,0.01,0.03,0.1, 8 probes,
max_measurements 1 (sigma 0.9). 4 x 8 x 3 = 96 extra calls (~5-6 min).
Pass: cross sensitivity agrees across eta within 2 SEM (naive is reported alongside and should not).
