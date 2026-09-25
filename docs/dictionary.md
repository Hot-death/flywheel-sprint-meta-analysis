# Data dictionary

## `data/effects.csv`
One row per primary standing-start linear sprint effect estimate used in the quantitative synthesis (53 rows). Key fields include stable effect/study identifiers, sprint distance, comparator class, analytic sample sizes, standardized effect, sampling variance, shared-arm identifiers, outcome identifiers, trial design, risk-of-bias restriction status, start-position sensitivity status, and provenance.

## `data/arms.csv`
Estimator inputs for the 53 effects, including arm sample sizes, baseline/post values where available, reported change scores where used, source location, verification notes, shared-arm identifiers, and the documented precision rule required to reproduce the analytical effect layer.

## `data/studies.csv`
One row per eligible study cluster (33 rows), with participant, intervention/comparator, dose, sprint-test, quantitative-status, risk-of-bias, and DOI fields.

## `data/risk_of_bias.csv`
Study-level risk-of-bias tool, overall judgment, quantitative status, and restricted-analysis inclusion indicator.

## Search files
`data/formal_queries.csv` and `data/update_queries.csv` contain the database queries for the two search waves. `data/databases.csv` contains database, date, syntax, and retrieval-count information. `data/screening.csv` contains the 721 exact-new update records and final consensus classifications. Database-specific query text is in `data/search/`.

## `data/provenance.csv`
Source-level values and notes for the recovered Raya-González et al. effects.
