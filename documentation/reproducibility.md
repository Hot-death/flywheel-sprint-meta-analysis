# Reproducibility

From the repository root, execute:

```r
source(file.path("R", "run_all.R"))
```

The workflow performs dependency checks, reconstructs the primary analysis, restricted/comparator analyses, moderator analyses, covariance-assumption scenarios, leave-one-study-cluster-out/start-position checks, small-study diagnostics, and analytical figure reconstructions, and validates central evidence-base counts and reported numerical results.

Outputs are written to `reproduced_outputs/` and `reproduced_figures/`. The final workflow step writes `environment/sessionInfo.txt` and `environment/package_versions.csv`, recording the R environment actually used for the reproduction attempt.

## Starting point

The computational starting point is `data/effect_level_data.csv`, the independently source-verified analytical dataset. The repository does not claim complete source-to-effect reconstruction for every row; see `repository_scope.md` for this boundary.

The publication-layout figures remain available in `figures/`; `reproduced_figures/` provides independently generated analytical checks rather than typesetting-identical copies.
