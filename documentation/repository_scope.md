# Repository scope

This repository supports **analysis reproducibility from the verified effect-level analytical dataset** used in the final meta-analysis. It provides the effect-level analytical dataset, eligible-study characteristics, study-level risk-of-bias classifications, search strategies and screening decisions, analysis code, reported model outputs, article figures, and source-level provenance documentation.

## Reproducibility boundary

The deposited workflow reproduces the reported statistical analyses, uncertainty estimates, sensitivity analyses, moderators, diagnostics, and analytical figures from `data/effect_level_data.csv`. It should not be interpreted as a complete source-to-effect reconstruction archive for every included comparison.

For some studies, complete source-level arm-specific baseline and postintervention means and standard deviations are not present in the public deposit. Those effect rows enter the reproducibility workflow from independently source-verified effect-level estimates and associated sampling-variance/dependency fields. Source-level arm data are included separately where a specific data-recovery, graph-digitization, or provenance issue required explicit documentation.

This distinction is intentional: **the final analyses are computationally reproducible from the deposited analytical dataset, whereas de novo reconstruction of every Hedges g directly from each original report is only partially supported by the public deposit.**

The deposit contains no individual participant data, private correspondence, credentials, or copyrighted publisher full texts.
