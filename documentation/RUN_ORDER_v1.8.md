# Reproducibility execution order — v1.8

From the repository root, run:

```r
source(file.path("R", "run_all.R"))
```

The workflow executes in this order:

1. dependency checks;
2. source/arm-level reconstruction of all 53 primary effects;
3. exact comparison of reconstructed `g` and `vi` with the frozen analytical effect layer;
4. primary three-level model and CR2/Satterthwaite inference;
5. restricted/comparator, moderator, covariance-sensitivity, leave-one-study-cluster-out, start-position, and small-study analyses;
6. analytical figure reconstruction;
7. numerical/content validation;
8. capture of the executing R environment.

The workflow stops before model fitting if any source-to-effect row fails validation.
