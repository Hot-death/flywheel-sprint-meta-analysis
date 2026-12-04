# Reproducibility materials — version 1.2.0

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

The revised dataset comprises 35 eligible study clusters (36 direct evidence reports and seven ancillary linked records). Of these, 33 clusters contribute 62 dependent effect estimates, with a sum of 858 across 74 distinct within-study analytic arms. Two clusters are included in the narrative synthesis only. The three-level random-effects estimate is Hedges' g = 0.276 (study-clustered CR2 95% CI 0.129–0.423; 95% prediction interval −0.295–0.847; generalized I² 56.7%; p = 0.000612). Certainty of evidence is very low. RoBMA model-averaged effects range from 0.005 to 0.046; all 95% credible intervals include zero.

## Reproduction

R 4.5.3, metafor 5.0-1 and clubSandwich 0.7.0. From the repository root:

```r
source("code/run.R", encoding = "UTF-8")
source("code/run_figures.R", encoding = "UTF-8")
```

The first entrypoint reproduces frequentist analyses from frozen effect-level inputs. The second regenerates Figures 1–3 and supplementary figures S1–S3. Outputs are written to `reproduced/`. The optional Bayesian analysis uses RoBMA 4.0.0, BayesTools 0.3.0 and JAGS (`FLYWHEEL_RUN_ROBMA=1`). Original Bayesian summaries and diagnostic warnings are supplied. The 4 December 2026 validation comprised three frequentist and figure runs; each passed 255 model comparisons, 56 figure checks and 102 Figure 3 comparisons. RoBMA was not refitted in those runs. Reproduction begins with frozen effect-level estimates, not full de novo extraction from the source reports. Two Korkmaz group baseline SDs remain unavailable for re-verification; no values were imputed.

## Contents

- `data/`: analysis inputs, study–report mapping, search strategies, screening dispositions, RoB, ROB-ME and GRADE assessments, baseline SD provenance.
- `code/`: statistical models, figure generation and citation-search code.
- `results/`: reference estimates and diagnostics.
- `figures/`: six figures and captions.
- `environment/` and `validation/`: R session information and numerical validation records.
- `docs/`: data dictionary, search provenance, protocol amendments and licence scope.

## Search and registration

Formal database search: 26 August 2026; database update: 1 September 2026; ClinicalTrials.gov and OpenAlex citation searches: 30 November 2026. OpenAlex coverage was incomplete for three backward paths and sparse for two; 39 of 40 seeds were resolved. Independent WHO ICTRP results were not fully retrieved. Unrecoverable historical stage counts were not estimated. Registry exports contain identifiers, titles and URLs. See `docs/Search_Provenance.md` for search accounting.

Retrospective OSF registration: https://doi.org/10.17605/OSF.IO/P7F3X. Version 1.2.0 supersedes the original 53-effect analysis. The protocol amendment record is in `docs/OSF_Revision_Update.md`.

## Licence

Author-owned code is MIT-licensed; author-created data, documentation, results and figures are CC BY 4.0 where the authors hold the requisite rights. Third-party materials retain applicable source-specific terms. Source participant-level rows and third-party full-text publications are not included.
