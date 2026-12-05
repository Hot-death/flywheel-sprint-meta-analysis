# Reproducibility materials — version 1.2.1

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

This version documents 35 eligible study clusters, 36 direct evidence reports and nine ancillary linked records. The quantitative synthesis comprises 62 dependent effects from 33 clusters, with a sum of 858 participants across 74 distinct within-study analytic arms. Two clusters contribute narrative evidence only. The primary three-level REML estimate is Hedges’ g = 0.276 (study-clustered CR2 95% CI 0.129 to 0.423; 95% prediction interval −0.295 to 0.847; generalized I² 56.7%). The certainty of evidence is very low. Archived RoBMA model-averaged estimates range from 0.005 to 0.046, with credible intervals including zero.

## Revision of start-offset analyses

The nominal start offset is the horizontal distance between the protocol-defined stationary reference position and the first timing gate initiating timing. Distances referenced to ground markings are accepted only when the relationship to the first timing gate is established. The post hoc 1 m threshold is operational rather than physiological. Exclusion of documented offsets ≥1 m yielded g = 0.273 (55 effects, 29 studies; 95% CR2 CI 0.157 to 0.389; 95% PI −0.014 to 0.561). Restriction to documented offsets below 1 m yielded g = 0.267 (31 effects, 16 studies; 95% CR2 CI 0.110 to 0.423; 95% PI 0.099 to 0.435). The exploratory continuous-offset slope was 0.007 per additional 0.10 m (37 effects, 19 studies; 95% CR2 CI −0.190 to 0.203). No change was made to primary effect estimates or sampling variances. Alternative coding of the two de Hoyo studies is reported separately.

## Reproduction

From the repository root, use R 4.5.3 with metafor 5.0-1 and clubSandwich 0.7.0:

```r
source("code/run.R", encoding = "UTF-8")
```

This entrypoint reproduces the four 5 December models under historical, strict and alternative coding. It writes new output under `reproduced/`. The original validated R script and reference inputs in `code/start_offset/` are unchanged. The 5 December run outputs, including historical-model and primary-identity validation, are preserved in `validation/Native_R_2026-12-05/`.

The preceding v1.2.0 archive contains the complete original frequentist, Bayesian and figure code, inputs and reference outputs. Extract that archive separately to reproduce the unchanged non-offset analyses using its original instructions. Its offset-specific results and Figures 1 and 3 are superseded; do not substitute them for the current results. Bayesian models were not refitted for v1.2.1. The current consolidated frequentist table identifies the source of each row; Q statistics not exported by the strict analysis are left missing rather than carried over from an incompatible model.

To regenerate the revised figures from the repository root, use Python with matplotlib, pandas, numpy and Pillow:

```sh
python code/figures/draw_figure1.py reproduced/figures
python code/figures/draw_figure3.py reproduced/figures
```

Figures 2 and S1–S3 retain the v1.2.0 outputs and reproduction code. Reproduction begins with effect-level inputs, not a complete re-extraction of all original reports. Two Korkmaz baseline SDs remain unavailable for source re-verification.

The distribution manifest can be checked with `python code/verify_archive.py`.

## Search and documentation

Formal database search: 26 August 2026; database update: 1 September 2026; ClinicalTrials.gov and OpenAlex: 30 November 2026; WHO ICTRP and the Fan et al. reference-list check: 5 December 2026. Incomplete citation retrieval and unrecoverable historical stage counts are documented in `docs/Search_Provenance.md`. Retrospective OSF registration: https://doi.org/10.17605/OSF.IO/P7F3X. The dated amendment is in `docs/OSF_Revision_Update.md`. Version 1.2.1 is assigned the DOI https://doi.org/10.5281/zenodo.24860572. The preceding public release is https://doi.org/10.5281/zenodo.22753677. The concept DOI for the version series is https://doi.org/10.5281/zenodo.22753676.

## Contents and licensing

- `data/`: current analysis inputs, study–report mapping, evidence assessments and search documentation.
- `code/`: current start-offset reproduction and revised figure generation.
- `results/`: current estimates and unchanged reference diagnostics.
- `figures/`: current six figures and captions.
- `validation/` and `environment/`: archived numerical checks and runtime information.
- `archive/`: unmodified preceding release for historical reproduction.

Author-owned code is MIT-licensed. Author-created data, documentation, results and figures are CC BY 4.0 where the authors hold the requisite rights. Third-party materials retain their applicable terms. Third-party full texts, trial contact details and source participant-level rows are not distributed here.
