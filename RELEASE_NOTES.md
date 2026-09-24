# Release notes — v1.7

This release is the reproducibility-closure package for the flywheel resistance training and standing-start linear sprint meta-analysis.

## Closure checks completed

- Manuscript and repository title synchronized.
- Repository keywords synchronized with the manuscript.
- Data-extraction workflow wording aligned with the documented verification process.
- Risk-of-bias workflow wording aligned with the two-reviewer process.
- Author-contact history and protocol deviation wording corrected.
- Data and Code Availability wording added and aligned with the actual reproducibility boundary.
- Environment capture script added.
- Manifest regenerated.
- Static checksum verification passed.
- Dataset row-count checks passed:
  - 53 effects
  - 33 eligible study clusters
  - 721 update-screening records
- ZIP integrity test passed.

## Reproducibility boundary

The package reproduces the reported analyses from the verified effect-level dataset. It does not claim complete source-to-effect reconstruction for every effect because complete arm-level pre/post source statistics are not included for all studies.

## Runtime note

A fresh native-R smoke test was not re-executed in the final closure environment because `Rscript` was unavailable there. The package therefore underwent static structure, manifest, row-count, CFF, checksum, and ZIP-integrity validation at closure.

## Frozen archive checksum

SHA-256:

`2cadd54014642b7c5ad154b957116b69daba070f5d45918593e7118655d27327`

Archive:

`Flywheel_Zenodo_Reproducibility_Closure_v1.7.zip`
