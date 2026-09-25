# Executing environment

This directory contains the environment captured during the native-R v1.8 closure run on 25 September 2026.

- R 4.5.3
- metafor 5.0.1
- clubSandwich 0.7.0
- Ubuntu 24.04.3 LTS

`sessionInfo.txt` records the executing session. `package_versions.csv` records the two analysis packages reported in the manuscript, and `all_package_versions.csv` records installed package versions from the validation environment.

Future reruns overwrite `sessionInfo.txt` and `package_versions.csv` through `R/06_capture_environment.R`.
