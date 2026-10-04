# Effect reconstruction

For flywheel arm 1 and comparator arm 2:

- Change within each arm = post - pre when both values are available; reported change means are used where explicitly deposited.
- Pooled baseline SD uses degrees-of-freedom weighting.
- Hedges correction: `cP = 1 - 3 / [4(n1+n2-2)-1]`.
- Sprint time is lower-better, so positive values are oriented in favor of flywheel training: `g = cP * (Change_comp - Change_FRT) / SDpre_pooled`.
- Main sampling variance uses the Morris-type equation with pre-post correlation r = 0.70.

For exact reproduction of the reference analytical dataset, `Precision_Rule` records the numerical precision at which each effect entered the analytical layer. Effects 1–49 were stored to three decimals before the corresponding variance was recomputed, whereas four later recovered effects retained source precision. Source-precision reconstructions and reference analytical values are both retained so this numerical convention is explicit; the resulting differences are below 0.001 in g and do not alter the displayed three-decimal effect estimates.

Inputs for three study clusters were digitized from published figures: pre- and post-intervention values for Xue et al. (2025) were digitized from individual data points, and baseline standard deviations for de Hoyo et al. (2015b) and Dou et al. (2026) were digitized and combined with the reported change means. The raw input type of each effect is recorded in `data/arms.csv`.

Source locations, derivation methods, independent verification notes, source-consistency notes, and shared-arm identifiers are retained in `data/arms.csv`.
