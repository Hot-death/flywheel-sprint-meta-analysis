# Data dictionary

## `data/effect_level_data.csv`
One row per primary standing-start linear sprint effect estimate used in the quantitative synthesis (53 rows).

- `effect_id`: stable repository effect identifier.
- `study_id`: stable repository study-cluster identifier.
- `study`: citation label used in the article.
- `contrast`: FRT versus comparator contrast.
- `distance_m`: sprint distance in metres.
- `comparator_class`: `active_non_FRT` or `passive_or_usual`.
- `n_frt`, `n_comparator`: analytic group sizes.
- `mean_change_frt`, `mean_change_comparator`: post minus pre change on the source scale.
- `hedges_g`: standardized between-group difference in change, oriented so positive values favor FRT.
- `sampling_variance_r0_70`: sampling variance under pre-post correlation r = 0.70.
- `ci_lower_conventional`, `ci_upper_conventional`: conventional effect-level 95% confidence interval.
- `arm_frt`, `arm_comparator`: study-arm identifiers used to represent shared-arm dependence.
- `outcome_id`: within-study sprint-outcome identifier.
- `randomized_trial`: indicator used for the RCT-only analysis.
- `included_in_rob_restricted_analysis`: indicator used for the risk-of-bias-restricted analysis.
- `start_offset_ge_1m`: indicator used in the sprint-start sensitivity analysis.
- `data_provenance`: concise source-verification status.

## `data/study_characteristics.csv`
One row per eligible study cluster (33 rows), including participant, intervention/comparator, dose, sprint-test, quantitative-status, risk-of-bias, and DOI fields.

## `data/risk_of_bias.csv`
Study-level risk-of-bias tool, overall judgment, quantitative status, and restricted-analysis inclusion indicator.

## Search files
`data/formal_search_queries.csv` and `data/update_search_queries.csv` contain the exact query strings for the two database-search waves. `data/database_search_summary.csv` links each database and search wave to the execution date, retrieval count, field syntax, and query file. `data/update_screening_decisions.csv` contains the 721 exact-new update records and final consensus classifications.

## `data/raya_gonzalez_2021_data_provenance.csv`
Arm-level values used for the recovered Raya-González et al. (28) effects, including the documented 30-m comparator change discrepancy.
