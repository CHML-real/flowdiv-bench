# Z-Image Turbo Phase 0-lite — first look (2026-12-11)

Runs: `runs/win-rtx3060/zi_base_20261211_132145` (probe off), `zi_eta_20261211_123309` (probe on),
flowdiv b04978a, torch 2.14.1+cu130. Latent (1, 16, 128, 128), D = 262144, sigmas 1.0 → 0, 8 steps.
Measurement at call 2, sigma 0.9, 8 Rademacher probes.

## Cost
- Sampling 25 s → 104 s; 24 extra model calls at ~3.3 s each ≈ one step each. As designed.
- Peak VRAM (allocator, after load) 0.485 → 0.499 GB (+2.8 %).

## Estimates

| eta | h | sensitivity ‖J‖²_F (± SEM) | trace (± SEM) |
|---|---|---|---|
| 0.003 | 0.00275 | 2.32e7 ± 6.6e5 | 42667 ± 1870 |
| 0.01 | 0.00918 | 3.02e6 ± 8.0e4 | 43442 ± 570 |
| 0.03 | 0.0275 | 8.06e5 ± 3.2e4 | 43475 ± 455 |

- Trace agrees across eta within 1 SEM: Tr J / D ≈ 0.166 at sigma 0.9. The difference noise of a
  bf16 model is uncorrelated with the probe, so it cancels in εᵀJε.
- Sensitivity falls roughly like 1/h²: it is dominated by output rounding noise, not by ‖J‖²_F.
  Model S(h) = A + B/h². From eta 0.01 and 0.03: B ≈ 210, A ≈ 5.3e5 (upper bound for ‖J‖²_F).
  eta 0.003 does not fit (h is below the bf16 input resolution ~0.008 near |x| ≈ 1, so the
  perturbation is partly rounded away). Conclusion: eta < 0.01 is invalid for bf16 models.

## Image identity — FAILED, cause unknown
- `zi_00001_.png` (probe run) vs `zi_00002_.png` (base run): max abs diff 248/255.
- Candidates: (a) probing leaks into the trajectory (e.g. the model reuses an output buffer),
  (b) run-to-run GPU nondeterminism (dynamic VRAM streaming, kernels), (c) first-run warm-up.
- flowdiv 3a-next adds per-call output digests, a mutation check and a re-evaluation check, and
  returns a copy of the measured output. Next runs decide between (a) and (b).

## Next runs (see plans/phase0-lite-zimage.md, round 2)
