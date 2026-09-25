# Reproducibility materials

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

This repository contains the data, code, reference results, searches, screening decisions, risk-of-bias data, and figures supporting the systematic review and meta-analysis.

## Evidence base

- 33 eligible study clusters
- 28 quantitative study clusters
- 53 primary standing-start sprint effects
- 5 eligible nonquantitative study clusters

Primary pooled result: Hedges g = 0.220; CR2 95% CI 0.079 to 0.361; 95% prediction interval -0.236 to 0.676; generalized I2 = 47.4%. Positive values favor flywheel resistance training.

## Contents

- `data/` — analytical data, estimator inputs, study characteristics, risk of bias, search material, and screening decisions
- `code/` — R scripts for effect reconstruction, meta-analysis, sensitivity analyses, diagnostics, figures, and checks
- `results/` — reference machine-readable results
- `figures/` — article figures in PDF and SVG formats
- `docs/` — methods, data dictionary, search notes, repository scope, and effect reconstruction details
- `environment/` — reported R session and package versions

## Reproduce

Reported environment: R 4.5.3, metafor 5.0.1, clubSandwich 0.7.0. From the repository root:

```r
source(file.path("code", "run.R"))
```

New results and figures are written to `reproduced/`.

## Registration

OSF registration: https://doi.org/10.17605/OSF.IO/P7F3X

## Keywords

flywheel training; resistance training; sprinting; speed; isoinertial training; athletic performance
