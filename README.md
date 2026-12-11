# flowdiv-bench

Local GPU runs and results for [flowdiv](https://github.com/CHML-real/flowdiv).
The package repo stays CPU-only in CI; everything that needs a real video model lives here.

## Layout

| Path | Contents |
|---|---|
| `machines/` | One file per machine: GPU, driver, CUDA, Python, torch, RAM, ComfyUI version. |
| `plans/` | Run plans (what to run, in which order, with which settings). |
| `runs/<machine>/<run_dir>/` | `summary.json` (+ `maps.pt` when small) copied from `work/output/flowdiv_phase0/`. |
| `scripts/` | Spec collection and ComfyUI setup helpers (Windows PowerShell). |

## Workflow

1. Run `flowdiv_bench.bat` (double-click or from cmd). It builds an isolated environment in `work/`:
   a venv, a fresh ComfyUI clone, torch (CUDA), flowdiv (editable) and the Phase 0 node.
   Models are read from the existing ComfyUI install via `extra_model_paths.yaml`; nothing else is touched.
   `flowdiv_bench.bat update` pulls ComfyUI and flowdiv first. `work/env.txt` records versions and commits.
2. (Optional) `scripts/collect_specs.ps1` → machine details for `machines/<machine>.md`.
3. Follow the plan in `plans/` (baseline run first, then probe runs).
4. Copy each `output/flowdiv_phase0/<run_dir>/` into `runs/<machine>/` and commit.

Generated videos are not committed (`.gitignore`).
