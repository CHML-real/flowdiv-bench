# flowdiv-bench

Local GPU runs and results for [flowdiv](https://github.com/CHML-real/flowdiv)
([PyPI](https://pypi.org/project/flowdiv/)). The package repo runs CPU tests only; everything that
needs a real model lives here. Results up to 2026-12-11 were measured with flowdiv 0.1.0
(main commits b04978a–37a0d4e, all before the 0.1.0 tag; each `summary.json` records its version).

## Results so far

| Model | Machine | Status | Analysis |
|---|---|---|---|
| Z-Image Turbo (bf16, 8 steps) | win-rtx3060 | Phase 0-lite complete | [analysis/2026-12-11-zimage-phase0-lite.md](analysis/2026-12-11-zimage-phase0-lite.md) |
| Wan 2.2 TI2V-5B (fp16, 20 steps, CFG 5) | win-rtx3060 | Phase 0 complete | [analysis/2026-12-11-wan22-5b-phase0.md](analysis/2026-12-11-wan22-5b-phase0.md) |
| Wan 2.2 A14B + Lightning | – | planned (needs GGUF and a 32 GB page file on 16 GB RAM) | [plans/phase0b-wan22-a14b-lightning.md](plans/phase0b-wan22-a14b-lightning.md) |

Phase 0 checks, in order: trajectory identical with probing on and off, extra GPU memory below
2 % of total VRAM, trace stable across eta, relative standard error below 10 %.

Results are mirrored to the Hugging Face dataset
[CHML-real/flowdiv-bench](https://huggingface.co/datasets/CHML-real/flowdiv-bench) by
`.github/workflows/hf-sync.yml` on every push that changes them (secret `HF_TOKEN` required).

## Layout

| Path | Contents |
|---|---|
| `flowdiv_bench.bat` | Builds and starts the isolated test environment (Windows). |
| `collect.bat` | Copies new results into `runs/`, checks trajectories and images, commits and pushes. |
| `workflows/` | ComfyUI workflows in API format with the probe node already wired in. |
| `plans/` | What to run, in which order, with which settings. |
| `runs/<machine>/<run_dir>/` | `summary.json` and small `maps.pt` per run. Never edited after commit. |
| `analysis/` | Readings of the runs, one file per model and date. |
| `machines/` | One file per machine: GPU, driver, CUDA, RAM, ComfyUI paths. |
| `scripts/` | `collect_runs.py`, spec collection and legacy install helpers. |

## Setup (Windows)

```bat
git clone https://github.com/CHML-real/flowdiv-bench.git
cd flowdiv-bench
flowdiv_bench.bat
```

`flowdiv_bench.bat` creates everything inside `work/` and changes nothing else on the machine:
a venv, a fresh ComfyUI clone, torch (CUDA 13 build), flowdiv (editable, from GitHub) and the
probe node. Models are read from an existing ComfyUI install through `extra_model_paths.yaml`
(set `MODELS_FROM` at the top of the file). ComfyUI starts on port 8189, so it can run next to
another ComfyUI on 8188. Delete `work/` to remove it all.

| Command | Effect |
|---|---|
| `flowdiv_bench.bat` | set up if needed, then start ComfyUI |
| `flowdiv_bench.bat update` | pull ComfyUI and flowdiv first (needed after every flowdiv change) |
| `flowdiv_bench.bat torch` | reinstall torch from `TORCH_INDEX` |
| `flowdiv_bench.bat setup` | set up only |

`work/env.txt` records Python, torch, GPU and the flowdiv and ComfyUI commits.

## Running a measurement

1. Drag a file from `workflows/` onto the ComfyUI page (press Ctrl+F5 first after an update).
2. Set **RandomNoise → control after generate → fixed**. Otherwise every run uses a new seed and
   runs cannot be compared.
3. In the `FlowDiv Phase0 Probe` node set the values from the plan. Give every run a new
   `run_name`: ComfyUI only re-executes nodes whose inputs changed.
4. Queue. The console prints `[flowdiv] phase0 results -> ...` when the run is saved.
5. Run `collect.bat`. It prints `trajectory <run> vs <baseline>: IDENTICAL` for every run that
   shares its initial noise with a probe-off baseline.

Probe node inputs that matter most:

| Input | Meaning |
|---|---|
| `probe_enabled` | `false` gives a baseline run that still records call digests |
| `etas` | relative finite-difference steps, comma separated (use >= 0.01) |
| `num_probes` | probes per measurement; standard error scales as 1/sqrt(n) |
| `max_measurements`, `stride` | how many sampler calls to measure, and every how many in-range calls |
| `sensitivity_method` | `cross` (robust, 3 calls per probe) or `naive` (1 call per probe) |
| `model_tag`, `cfg`, `distilled` | run context; decides which quantities are reported |

## Rules

- Results are traceable: each `summary.json` records the flowdiv version, torch, GPU, noise seed,
  sigmas, call digests and self-checks.
- Files under `runs/` are measurements and are not edited after commit; corrections go in
  `analysis/`.
- Generated images and videos are not committed (`.gitignore`).

## License

CHML Restricted License (Korea Exclusion) v1.0 — see [LICENSE](LICENSE).
Use by nationals and legal entities of the Republic of Korea is not permitted, except for the author, Chaemun Lee (이채문).
Versions released before 2026-12-17 remain under the MIT License.
