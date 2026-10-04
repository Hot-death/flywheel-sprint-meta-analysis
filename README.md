# Reproducibility materials

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

This repository contains the data, code, reference results, searches, screening decisions, risk-of-bias data, and figures supporting the systematic review and meta-analysis.

## Evidence base

- 33 eligible study clusters
- 28 quantitative study clusters (780 participants in the analytic groups)
- 53 primary standing-start sprint effects
- 5 eligible nonquantitative study clusters

Primary pooled result: Hedges g = 0.220; CR2 95% CI 0.079 to 0.361; 95% prediction interval -0.236 to 0.676; generalized I² = 47.4%; Q_E(52) = 94.49, p < 0.001. Positive values favor flywheel resistance training. In the multilevel robust Bayesian sensitivity analysis, model-averaged effects were 0.032 to 0.083 and all 95% credible intervals included zero. Certainty of evidence (GRADE): very low.

## Contents

- `data/` — analytical data, estimator inputs, study characteristics, risk of bias, search material, and screening decisions
- `code/` — R scripts for effect reconstruction, meta-analysis, sensitivity analyses, diagnostics, figures, and checks
- `results/` — reference machine-readable results
- `figures/` — article figures (Figures 1–3) and supplementary figures (Figures S1–S2)
- `docs/` — methods, data dictionary, search notes, repository scope, and effect reconstruction details
- `environment/` — verified package versions for the local reproducibility run
- `reproducibility/` — final-dataset RoBMA rerun evidence, fitted objects, exact rerun input, session information, and SHA-256 provenance

## Reproduce

Verified local environment: R 4.5.3 (Windows UCRT), metafor 5.0.1, clubSandwich 0.7.0, RoBMA 4.0.0. From the repository root:

```r
source(file.path("code", "run.R"))
```

The run reconstructs the 53 effects, fits the primary, sensitivity, moderator, covariance-grid, leave-one-out, small-study, and influence analyses, draws analytical versions of Figures 1–3 and S1–S2, and checks the results against the reported values. New results and figures are written to `reproduced/`.

The robust Bayesian meta-analysis (RoBMA 4.0.0; requires JAGS) is run separately with `code/robma.R`; its reference output is `results/robma_prior_sensitivity.csv`. A completed reproducibility rerun on the final 53-effect/28-cluster dataset is archived in `reproducibility/robma_final_rerun/`, including the exact exported rerun input, three fitted RDS objects, model summaries, Windows session information, execution provenance, and SHA-256 hashes.

## Registration

OSF registration (retrospective): https://doi.org/10.17605/OSF.IO/P7F3X

## Licence

Data, results, documentation, and figures: CC BY 4.0. Code: MIT.

## Keywords

flywheel training; resistance training; sprinting; speed; isoinertial training; athletic performance
