# Reproducibility materials: flywheel resistance training and standing-start linear sprint performance

This repository accompanies the systematic review and meta-analysis:

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

## Evidence base

- 33 eligible study clusters
- 28 quantitative study clusters
- 53 primary standing-start sprint effect estimates
- 5 eligible study clusters that did not contribute quantitatively

Primary pooled result (rounded as reported):

- Hedges g = 0.220
- CR2 95% CI = 0.079 to 0.361
- t-based 95% prediction interval = -0.236 to 0.676
- generalized I2 = 47.4%

Positive effect sizes favor flywheel resistance training.

## Reproducibility scope

Version 1.8 closes the source-to-effect layer for all 53 primary quantitative effects. The deposit contains sufficient study-level source inputs to reconstruct each final Morris controlled pretest-posttest standardized effect, the frozen analytical effect-level dataset, dependency fields, risk-of-bias classifications, exact search and screening records, analysis code, machine-readable reference outputs, article figures, and the captured native-R environment.

Fifty effects contain complete arm-specific pre/post means and baseline SDs. Three effects use reported arm change means together with independently verified baseline SDs because complete pre/post means were not available in the source layer. These rows still contain all inputs required by the frozen estimator; unavailable source values are not invented. See `documentation/source_to_effect_reconstruction.md`.

The source-to-effect reconstruction reproduces 53/53 frozen `g` and `vi` values exactly. The full model workflow was also executed under R 4.5.3 with metafor 5.0.1 and clubSandwich 0.7.0. Repeated multilevel model fits can show machine-level floating-point differences across generated summary files/platforms; the validation workflow uses prespecified numerical tolerances and the reported rounded results are unchanged.

## Repository contents

- `data/` — source/arm-level inputs for the 53 primary effects, frozen effect targets, effect-level analytical data, eligible-study characteristics, risk-of-bias data, exact formal/update search material, update-screening decisions, and source-provenance files.
- `R/` — source-to-effect construction, primary model, sensitivity/moderator analyses, small-study diagnostics, analytical figure reconstruction, validation, and environment capture.
- `outputs/` — machine-readable reference outputs and the 53-row effect-reconstruction validation table.
- `figures/` — vector versions of the three article figures.
- `documentation/` — extraction template, source-to-effect audit, data dictionary, search documentation, analytical methods, software versions, repository scope, and run order.
- `environment/` — `sessionInfo()` and package versions from the native-R closure run.
- `audit/` — source-to-effect alignment, numerical comparison, figure visual review, and frozen-v1.7 integrity evidence.

## Reproducing the quantitative analysis

The closure run used R 4.5.3, metafor 5.0.1, and clubSandwich 0.7.0. From the repository root:

```r
source(file.path("R", "run_all.R"))
```

The workflow first reconstructs and validates all 53 effects. It then rebuilds the primary model, restricted/comparator analyses, moderator analyses, covariance-assumption scenarios, leave-one-study-cluster-out/start-position checks, small-study diagnostics, and analytical figures. Reproduced outputs are written to `reproduced_outputs/`, analytical figure reconstructions to `reproduced_figures/`, and the executing environment to `environment/`.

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
