# Repository scope

This repository supports both **source-to-effect reconstruction for all 53 primary quantitative effects** and reproduction of the final meta-analytic workflow.

## Source-to-effect layer

`data/arm_level_inputs_53.csv` contains the sufficient study-level inputs used by the frozen Morris controlled pretest-posttest estimator. Fifty effects have complete arm-specific pre/post means. Three effects use reported arm change means plus independently verified baseline SDs; unavailable pre/post values are left missing rather than fabricated.

`R/00_construct_effects_from_arms.R` reconstructs source-precision Hedges g, applies the documented historical precision bridge used by the frozen analysis, recomputes the sampling variance at r = 0.70, and requires exact agreement with the 53 frozen analytical targets before model fitting proceeds.

## Analysis layer

The remaining scripts reproduce the three-level meta-analysis, CR2/Satterthwaite inference, restricted/comparator analyses, moderator analyses, covariance-assumption scenarios, leave-one-study-cluster-out/start-position checks, small-study diagnostics, and analytical figure reconstructions.

The deposit contains no individual participant data, private correspondence, credentials, or copyrighted publisher full texts.
