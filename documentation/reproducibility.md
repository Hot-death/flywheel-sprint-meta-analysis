# Reproducibility

From the repository root, execute:

```r
source(file.path("R", "run_all.R"))
```

## Gate 1 — source to effect

The workflow first reads `data/arm_level_inputs_53.csv` and reconstructs all 53 primary effects. It validates reconstructed Hedges g and sampling variance against the frozen analytical targets. Any mismatch stops execution before model fitting.

## Gate 2 — full analysis

After Gate 1 passes, the workflow reconstructs the primary model, restricted/comparator analyses, moderator analyses, covariance-assumption scenarios, leave-one-study-cluster-out/start-position checks, small-study diagnostics, and analytical figure reconstructions.

Outputs are written to `reproduced_outputs/` and `reproduced_figures/`. The final workflow step writes `environment/sessionInfo.txt` and `environment/package_versions.csv`.

## Native-R closure run

The v1.8 closure run completed successfully under R 4.5.3 on Ubuntu 24.04.3 with metafor 5.0.1 and clubSandwich 0.7.0. Source-to-effect validation was exact for 53/53 rows. The primary model reproduced the frozen analytical result; covariance-sensitivity reruns showed only very small floating-point differences within the validation tolerances. See `audit/`.

Publication-layout figures remain in `figures/`; newly generated analytical checks are written to `reproduced_figures/`.
