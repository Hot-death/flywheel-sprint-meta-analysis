# Analytical methods

Effect sizes follow the controlled pretest-posttest framework described in the article, using the pooled baseline standard deviation and a small-sample Hedges correction. Sprint-time effects are sign-oriented so that positive Hedges g values favor flywheel resistance training.

The primary sampling-variance assumption uses a pre-post correlation of r = 0.70. Dependence among effects within study clusters is represented with a non-diagonal sampling variance-covariance matrix. Shared treatment or comparator arms are represented by the deposited arm identifiers and group sizes; within-study outcome dependence is represented using rho = 0.70 in the primary model.

The primary synthesis is a three-level random-effects model fitted by restricted maximum likelihood with effects nested within study clusters. Study-clustered CR2 inference uses Satterthwaite degrees of freedom. Prediction intervals use a t critical value with K - 2 degrees of freedom, where K is the number of study clusters in the corresponding analysis. The same prediction-interval convention is used for the primary, sensitivity, and covariance-assumption analyses.

The reported software environment was R 4.5.3 with metafor 5.0-1 and clubSandwich 0.7.0.
