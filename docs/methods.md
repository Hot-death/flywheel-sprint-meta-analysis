# Analytical methods

Effect sizes use a controlled pretest-posttest standardized mean difference (Morris, 2008) with the pooled baseline standard deviation and a Hedges small-sample correction. Sprint-time effects are oriented so that positive Hedges g values favor flywheel resistance training.

The primary sampling-variance assumption uses a pre-post correlation of r = 0.70. Dependence among effects within study clusters is represented with a non-diagonal sampling variance-covariance matrix (`metafor::vcalc`). Shared treatment or comparator arms are represented by deposited arm identifiers and group sizes; within-study outcome dependence uses rho = 0.70 in the primary model.

The primary synthesis is a three-level random-effects model fitted by restricted maximum likelihood with effects nested within study clusters. Study-clustered CR2 inference uses Satterthwaite degrees of freedom. Prediction intervals use a t critical value with K - 2 degrees of freedom, where K is the number of study clusters in the corresponding analysis. Heterogeneity is summarized with the residual Q_E test and generalized I².

Sensitivity analyses: randomized controlled trials only; exclusion of study clusters judged High risk (RoB 2) or Serious risk (ROBINS-I) for the primary sprint result; the registered 4 x 4 covariance grid (pre-post r and within-study rho each 0.30, 0.50, 0.70, 0.90); leave-one-study-cluster-out; studentized residuals and Cook's distances (descriptive only); and a multilevel robust Bayesian meta-analysis (RoBMA 4.0.0; study cluster as the clustering variable; prior scales 0.5x, 1x, and 2x; seed 20260827).

Moderators: sprint distance (per +10 m) and comparator type (passive/usual = 1; active non-FRT = 0), each in a univariable model with the primary covariance structure.

Post hoc analyses: decomposition of sprint distance into between-study and within-study components; the residual Q_E statistic; exclusion of the single 60-m effect; and exclusion of studies with a documented start at least 1 m behind the first timing gate.

Small-study diagnostics: an asymmetry regression for standardized mean differences (predictor sqrt(1/n1 + 1/n0)), conventional Egger regression, PET, and PEESE, each fitted with the primary covariance structure and CR2 inference.

Reported analysis environment: R 4.5.3, metafor 5.0.1, clubSandwich 0.7.0, and RoBMA 4.0.0.

Risk-of-bias judgments correspond to the prespecified primary postintervention sprint result within each eligible study cluster; they are not whole-study quality scores.
