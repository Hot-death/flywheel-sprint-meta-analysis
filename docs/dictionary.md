# Data dictionary

## `data/effects.csv`
One row per primary standing-start linear sprint effect estimate used in the quantitative synthesis (53 rows).

| Variable | Description |
|---|---|
| effect_id | Effect identifier |
| study_id | Study-cluster identifier; reports describing the same participant cohort share one identifier |
| study | First author and year of the primary report |
| contrast | FRT arm versus comparator arm, using the arm labels of the source report |
| distance_m | Cumulative sprint distance from a standing start (m) |
| comparator_class | `active_non_FRT` = additional structured non-flywheel training; `passive_or_usual` = usual sport training or no additional resistance training |
| n_frt, n_comparator | Analytic sample sizes |
| mean_change_frt, mean_change_comparator | Mean sprint-time change (s; post minus pre; negative = faster) |
| hedges_g | Controlled pre-post standardized mean difference; positive values favor FRT |
| sampling_variance_r0_70 | Sampling variance with a pre-post correlation of 0.70 |
| ci_lower_conventional, ci_upper_conventional | Conventional 95% confidence interval from the sampling variance |
| arm_frt, arm_comparator | Arm identifiers used to code shared arms in the covariance matrix |
| outcome_id | Outcome identifier used to code dependent outcomes within study clusters |
| randomized_trial | `yes` = randomized controlled trial; `no` = nonrandomized controlled trial |
| included_in_rob_restricted_analysis | `yes` if retained after excluding High (RoB 2) or Serious (ROBINS-I) risk of bias |
| start_offset_ge_1m | `yes` if the source report documented a start at least 1 m behind the first timing gate |
| data_provenance | `registration_dataset` (43 effects available at registration, 29 August 2026); `update_search` (3 effects from the 1 September 2026 update search); `published_data_recovery` (4 effects); `contrast_review` (3 effects) |

## `data/arms.csv`
Estimator inputs for the 53 effects: arm sample sizes, baseline and post values where available, reported change means where used, raw input type and derivation method, source and source location, verification notes, shared-arm identifiers, evidence source (`Source_Status`), and the documented precision rule required to reproduce the analytical effect layer.

## `data/studies.csv`
One row per eligible study cluster (33 rows), with participant, intervention/comparator, dose, sprint-test, quantitative-status, primary-result risk-of-bias, and DOI fields.

## `data/risk_of_bias.csv`
Risk-of-bias tool and overall judgment for the designated primary postintervention sprint result in each study cluster, the restricted-analysis inclusion indicator, quantitative status, the domains responsible for High or Serious ratings, and the assessment basis.

## Search files
`data/formal_queries.csv` and `data/update_queries.csv` contain the database queries for the two search waves. `data/databases.csv` contains database, date, syntax, and retrieval-count information. `data/search_counts.csv` contains the study-selection counts shown in Figure 1. `data/screening.csv` contains the 721 new update-search records and their consensus classifications. Database-specific query text is in `data/search/`.

## `data/provenance.csv`
Source-level values and notes for the recovered Raya-González et al. (2021a) effects.
