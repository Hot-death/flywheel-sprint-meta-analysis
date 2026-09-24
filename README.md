# Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance

## Reproducibility repository

This repository contains reproducibility materials for the systematic review and meta-analysis:

**Effects of Flywheel Resistance Training on Standing-Start Linear Sprint Performance: A Systematic Review and Meta-Analysis**

The review evaluates repeated flywheel resistance training (FRT) relative to non-FRT comparators for standing-start linear sprint performance.

## Evidence base

- 33 eligible study clusters
- 28 quantitative study clusters
- 53 primary effect estimates
- 721 records in the high-sensitivity update-screening set
- Primary pooled comparative standardized effect: Hedges g = 0.220
- CR2 95% CI: 0.079 to 0.361
- t-based 95% prediction interval: -0.236 to 0.676

## Reproducibility scope

The archive is designed to reproduce the reported analyses from the verified effect-level analytical dataset.

It includes the analytical dataset, eligible-study characteristics, risk-of-bias classifications, search and screening documentation, statistical code, machine-readable outputs, and analytical figure-reconstruction files.

The public reproducibility boundary is intentional: complete source-level arm-specific pre/post statistics required to reconstruct every standardized effect de novo are not available for every study.

## Main execution command

From the repository root:

```r
source(file.path("R", "run_all.R"))
```

or from a shell with Rscript available:

```bash
Rscript -e 'source(file.path("R","run_all.R"))'
```

## Software environment

The analysis workflow is aligned with:

- R 4.5.3
- metafor 5.0.1
- clubSandwich 0.7.0

The repository includes environment-capture code so that `sessionInfo()` and package versions can be recorded during execution.

## Version

Repository closure package: **v1.7**

SHA-256 for the frozen archive:

`2cadd54014642b7c5ad154b957116b69daba070f5d45918593e7118655d27327`

Target archive name:

`Flywheel_Zenodo_Reproducibility_Closure_v1.7.zip`

## Authors

- Yijin Jiang
- Ziyan Yan
- Xin Hong
- Jiaoxiang Tang
- Shiyong Li
- Lehai Lin

## Keywords

flywheel training; resistance training; sprinting; speed; isoinertial training; athletic performance

## Citation

Please cite the associated manuscript and, once available, the archived Zenodo release. Repository and DOI metadata should be updated only after the final public release is minted.
