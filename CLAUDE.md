# flowdiv-bench — working rules

- Results repo for flowdiv. Files in English; explanations to the maintainer (채문) in Korean, short.
- Never edit files under `runs/` after they are committed: they are measurements.
  Analysis goes in `plans/` or a new `analysis/` file.
- Every result must be traceable to a machine file and a flowdiv commit (recorded in summary.json `environment`).
- Design rules come from the flowdiv repo (`docs/dev/`): forward passes only, every estimate with its standard error,
  never evaluate at a sigma the sampler does not use.
- Commits: author Chaemun Lee <288949081+CHML-real@users.noreply.github.com>; tools as Co-authored-by.
