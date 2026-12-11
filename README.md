# flowdiv-bench

Local GPU runs and results for [flowdiv](https://github.com/CHML-real/flowdiv).
The package repo stays CPU-only in CI; everything that needs a real video model lives here.

## Layout

| Path | Contents |
|---|---|
| `machines/` | One file per machine: GPU, driver, CUDA, Python, torch, RAM, ComfyUI version. |
| `plans/` | Run plans (what to run, in which order, with which settings). |
| `runs/<machine>/<run_dir>/` | `summary.json` (+ `maps.pt` when small) copied from `ComfyUI/output/flowdiv_phase0/`. |
| `scripts/` | Spec collection and ComfyUI setup helpers (Windows PowerShell). |

## Workflow

1. `scripts/collect_specs.ps1` → paste the output into `machines/<machine>.md`.
2. `scripts/install_phase0.ps1` → installs flowdiv into ComfyUI's Python and copies the Phase 0 node.
3. Follow the plan in `plans/` (baseline run first, then probe runs).
4. Copy each `output/flowdiv_phase0/<run_dir>/` into `runs/<machine>/` and commit.

Generated videos are not committed (`.gitignore`).
