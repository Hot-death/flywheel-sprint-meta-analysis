# Reproducibility materials: flywheel resistance training and standing-start linear sprint performance

This repository accompanies the systematic review and meta-analysis:

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

## Evidence base

- 33 eligible study clusters
- 28 quantitative study clusters
- 53 primary standing-start sprint effect estimates
- 5 eligible study clusters that did not contribute quantitatively

Primary pooled result:

- Hedges g = 0.220
- CR2 95% CI = 0.079 to 0.361
- t-based 95% prediction interval = -0.236 to 0.676
- generalized I2 = 47.4%

Positive effect sizes favor flywheel resistance training.

## Reproducibility scope

The deposit is designed to reproduce the reported meta-analytic results from the **verified effect-level analytical dataset**. It includes the effect identifiers, study/contrast metadata, sample sizes, effect estimates, sampling variances, dependency fields, risk-of-bias classifications, exact search strategies, screening decisions, code, outputs, and figure-reconstruction inputs required for that analytical workflow.

For some studies, the deposit does **not** contain every source-level baseline and postintervention arm mean and SD needed to reconstruct the standardized effect from the original article de novo. In those cases, reproduction begins from the independently source-verified effect-level analytical estimate. Source-level arm data and provenance are included where a specific recovery or derivation issue required explicit documentation. See `documentation/repository_scope.md`.

## Repository contents

- `data/` — verified effect-level analytical data, study characteristics, risk-of-bias classifications, exact formal and update search queries, update-screening decisions, search-flow counts, and source-level provenance files.
- `R/` — scripts for the primary model, sensitivity analyses, moderator analyses, small-study diagnostics, analytical figure reconstruction, numerical/content validation, and environment capture.
- `outputs/` — machine-readable reference results reported with the article.
- `figures/` — vector versions of the three article figures.
- `documentation/` — data dictionary, search documentation, analytical methods, reported software versions, repository scope, and reproducibility notes.
- `environment/` — created by the workflow at run time and populated with `sessionInfo()` and package versions.

## Reproducing the quantitative analysis

The reported analysis used R 4.5.3, metafor 5.0.1, and clubSandwich 0.7.0. From the repository root:

```r
source(file.path("R", "run_all.R"))
```

Reproduced tables are written to `reproduced_outputs/`, complete analytical figure reconstructions to `reproduced_figures/`, and the executing R environment to `environment/`.

The workflow reconstructs the primary model, restricted/comparator analyses, moderator analyses, covariance-assumption scenarios, leave-one-study-cluster-out/start-position checks, small-study diagnostics, and analytical figure outputs from the deposited effect-level data.

## Search documentation

The exact formal five-database queries from 26 August 2026 and the exact high-sensitivity update queries from 1 September 2026 are included. The update search returned 1,900 records; 894 remained after exact deduplication, 173 overlapped with the original corpus, and 721 exact-new records underwent consensus screening.

## Registration

OSF registration DOI: https://doi.org/10.17605/OSF.IO/P7F3X

OSF project: https://osf.io/phwgk

The registration was retrospective and is described as such in the article.

## Keywords

flywheel training; resistance training; sprinting; speed; isoinertial training; athletic performance

## Citation

Please cite the associated journal article when available and the version-specific Zenodo DOI for this repository.
