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
- flowdiv 13e78da adds per-call output digests, a mutation check and a re-evaluation check, and
  returns a copy of the measured output. Next runs decide between (a) and (b).

## Next runs (see plans/phase0-lite-zimage.md, round 2)

## Round 2 (zi_base2, zi_base3, zi_eta2) — flowdiv 13e78da

- `self_checks` at the measured call: output mutated 0.0, re-evaluation diff 0.0. Probing does not
  leak into the returned output and the model is deterministic at a fixed input.
- All 5 images differ everywhere (mean abs 34–52 / 255, >99.9 % of pixels): these are different
  images, not numerical drift. Cause: in the GUI, `control_after_generate` on RandomNoise (and on
  the probe node's `seed` input) defaults to randomize, so every queue used a new noise seed
  (the base run recorded probe seed 504797864). Baseline runs were not instrumented, so this could
  not be confirmed from digests. Fixed in flowdiv (next commit): baselines record call digests,
  `noise_seed` and `initial_digest`; the probe input is renamed `probe_seed`.
- Sensitivity at sigma 0.9 (zi_eta2): eta 0.01 / 0.03 / 0.1 → 3.14e6 / 8.84e5 / 3.71e5.
  Trace: 43642 ± 608 / 43189 ± 293 / 43464 ± 187 — again consistent.
  A + B/h² fits badly (B ≈ 212 from 0.01/0.03, ≈ 424 from 0.03/0.1), so a two-eta extrapolation
  is not a valid correction. Candidate: cross-product of two differences with disjoint evaluation
  points, E[D1·D2] = ‖Jε‖² + O(h), which cancels the rounding roughness if it decorrelates.

## Round 3
Set RandomNoise `control after generate` to **fixed** before queueing. Runs: zi_base4, zi_base5
(probe off), zi_eta3 (probe on, etas 0.01,0.03,0.1). Pass: base4 = base5 digests and images
identical; eta3 digests equal to base4 at every call.

## Round 3 — PASS (flowdiv 29c3325, RandomNoise fixed)

Note: the probe-on run was queued without renaming, so it is stored as
`zi_base5_20261211_160928` (probe_enabled = true). `zi_base5_20261211_160710` is the probe-off run.

- Same noise seed 885601364929375 and identical initial noise digest in all three runs.
- Call digests identical at all 8 calls and identical final latent digest, probe on vs off.
- Images zi_00006/7/8: max abs diff 0. Probing leaves the trajectory bit-identical.
- Self-check at the measured call: mutation 0.0, re-evaluation 0.0.
- Peak VRAM 0.4849 / 0.4851 → 0.4998 GB (+3.1 %, within 5 %). Time 34 s → 120 s (24 probe
  calls + 1 re-evaluation).
- Trace at sigma 0.9: 44567 ± 453 / 44172 ± 392 / 43831 ± 157 (eta 0.01 / 0.03 / 0.1),
  all within 2 SEM of each other.
- Sensitivity still noise-dominated (3.18e6 / 9.11e5 / 3.94e5); estimator change pending.

Phase 0-lite criteria 1 (identity) and 2 (VRAM) pass; trace passes criterion 3. Sensitivity fails
criterion 3 until the estimator is fixed.

## Round 4 — zi_n32, zi_sig (flowdiv 29c3325)

Both runs: call digests identical to zi_base4 at every call; all self-checks 0.0.

- n = 32 at sigma 0.9: Tr = 44047 ± 295 (relative SEM 0.67 %, criterion < 10 %: PASS).
  Agrees with the n = 8 value 44567 ± 453 (difference 520, combined SEM 541).
- Cost: 32 probes + 1 re-evaluation → 143 s; 6 measurements x 8 probes → 209 s.

Trace profile (eta 0.01, 8 probes, D = 262144):

| call | sigma | Tr J / D | rel SEM | div u = (Tr J − D)/sigma |
|---|---|---|---|---|
| 2 | 0.900 | 0.170 | 1.0 % | −2.42e5 |
| 3 | 0.833 | 0.180 | 0.8 % | −2.58e5 |
| 4 | 0.750 | 0.213 | 0.7 % | −2.75e5 |
| 5 | 0.643 | 0.242 | 0.5 % | −3.09e5 |
| 6 | 0.500 | 0.279 | 0.3 % | −3.78e5 |
| 7 | 0.300 | 0.318 | 0.2 % | −5.96e5 |

Tr J / D rises smoothly and monotonically as noise falls: at high noise the x0 prediction depends
weakly on x; closer to the data it tracks x more. Relative SEM shrinks with sigma, so fewer probes
suffice late in sampling. (Posterior-variance reading is gated off: distilled, 8 steps.)

Phase 0-lite status: identity PASS, VRAM PASS, trace stability PASS, SEM PASS.
Sensitivity: FAIL (rounding-noise dominated) — estimator rework in flowdiv before Wan 5B.
