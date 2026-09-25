# Effect reconstruction

For flywheel arm 1 and comparator arm 2:

- Change within each arm = post - pre when both values are available; reported change means are used where explicitly deposited.
- Pooled baseline SD uses degrees-of-freedom weighting.
- Hedges correction: `cP = 1 - 3 / [4(n1+n2-2)-1]`.
- Sprint time is lower-better, so positive values are oriented in favor of flywheel training: `g = cP * (Change_comp - Change_FRT) / SDpre_pooled`.
- Main sampling variance uses the Morris-type equation with pre-post correlation r = 0.70.

A documented precision rule is retained to reproduce the analytical layer exactly: effects 1–49 use g rounded to three decimals before variance is recomputed, whereas effects 50–53 retain full-precision g. The reconstructed and analytical values match for all 53 effects.

Source locations, derivation methods, reviewer-verification notes, source-consistency notes, and shared-arm identifiers are retained in `data/arms.csv`.
