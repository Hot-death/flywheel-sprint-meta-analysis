# Reproducibility validation

## Final RoBMA rerun

`robma_final_rerun/` contains the completed reproducibility rerun of the final
53-effect / 28-study-cluster multilevel Robust Bayesian Meta-Analysis.

The rerun used:

- R 4.5.3 (Windows UCRT)
- RoBMA 4.0.0
- JAGS 4.3.2
- model type PSMA
- study-cluster identifier as the clustering variable
- 5,000 adaptation, 5,000 burn-in, and 10,000 sampling iterations
- seed 20260827
- prior-scale sensitivity at 0.5x, 1x, and 2x

The directory includes the exact exported analysis input, three fitted RDS
objects, model summaries, component outputs, session information, execution
provenance, and a SHA-256 manifest.

This is a final-dataset reproducibility rerun. It should not be interpreted as
a claim that the originally executed historical 53x28 script was recovered
byte-for-byte. The current final analysis code was rerun against the frozen
final analytical dataset and reproduced the reported RoBMA results.

The 48 runtime warnings recorded in the archive were Windows/JAGS
character-encoding warnings generated while parsing module-loading messages;
no model-fitting, sampling, or convergence failure was reported. Exact
heterogeneity inclusion Bayes factors are not used for substantive inference
because Monte Carlo error was high for the rarely sampled no-heterogeneity
models.
