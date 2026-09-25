# Source-to-effect reconstruction audit

## Purpose

The v1.7 repository reproduced the submitted analyses from a verified effect-level dataset. This v1.8 patch exposes the preceding source-to-effect layer so that a third party can inspect how each of the 53 primary standing-start effects is constructed.

## Estimator

For intervention/FRT arm 1 and comparator arm 2:

- Change within each arm = post - pre.
- Pooled baseline SD uses baseline degrees-of-freedom weighting.
- Hedges correction: `cP = 1 - 3 / [4(n1+n2-2)-1]`.
- Because sprint time is lower-better, positive values are oriented in favor of FRT:
  `g = cP * (Change_comp - Change_FRT) / SDpre_pooled`.
- Main sampling variance uses the frozen Morris-type equation with pre-post correlation `r = 0.70`.

## Input completeness

Fifty effects contain complete arm-specific pre/post means and baseline SDs.

Three effects do not have complete pre/post means in the source layer but do have all inputs required by the frozen estimator:
- FE010 and FE011: reported arm change means plus independently verified graph-derived pretest SDs.
- FE031: reported arm change means plus independently verified digitized pretest SDs.

No unavailable pre/post mean is invented or back-filled.

## Historical precision bridge

A row-by-row reconstruction audit identified a deterministic precision rule in the frozen analytical layer:
- FE001–FE049: source-precision g -> round to 3 decimals -> recompute vi.
- FE050–FE053: retain full-precision g -> recompute vi.

Applying this rule reproduces the frozen `g` and `vi` values exactly for 53/53 effects.

This rule is retained only for exact reproducibility of the already-frozen manuscript analysis. The source-precision reconstruction is also preserved in the validation output so the precision step is visible.

## Provenance

`arm_level_inputs_53.csv` contains source identifiers/URLs, source locations, derivation method, reviewer-verification notes, source-consistency notes, and shared-arm identifiers where applicable.

The file intentionally retains documented source inconsistencies rather than silently reconciling them.
