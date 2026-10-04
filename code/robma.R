# Multilevel Robust Bayesian Meta-Analysis (RoBMA)
# Final evidence base: 53 effects nested in 28 independent study clusters
# Purpose: supplementary publication-bias sensitivity analysis
#
# Analysis specification used for the final-dataset RoBMA rerun:
#   RoBMA 4.0.0
#   measure = "SMD"
#   cluster = study_id
#   model_type = "PSMA"
#   adapt = 5000; burnin = 5000; sample = 10000
#   seed = 20260827
#   prior-scale sensitivity: 0.5x, 1x, and 2x
#
# Repository note:
#   The final analytical data are read from data/effects.csv. The reference
#   numerical summary is deposited in results/robma_prior_sensitivity.csv.
#   This RoBMA analysis is run separately from code/run.R because it requires
#   RoBMA/JAGS and is computationally more intensive than the frequentist run.

options(stringsAsFactors = FALSE)
options(width = 140)

required_pkg <- "RoBMA"
if (!requireNamespace(required_pkg, quietly = TRUE)) {
  stop(
    "Package 'RoBMA' is required. The reported analysis used RoBMA 4.0.0 ",
    "with a working JAGS installation. Install the matching environment before rerunning."
  )
}

library(RoBMA)

pkg_ver <- as.character(packageVersion("RoBMA"))
if (pkg_ver != "4.0.0") {
  warning(
    paste0(
      "The reported analysis used RoBMA 4.0.0, but installed version is ",
      pkg_ver,
      ". Record the version and review compatibility before treating the rerun as exact."
    )
  )
}

# Run from the repository root, e.g. source(file.path("code", "robma.R")).
input_file <- file.path("data", "effects.csv")
if (!file.exists(input_file)) {
  stop("Input file not found: data/effects.csv. Run this script from the repository root.")
}

dat <- read.csv(input_file, check.names = FALSE, fileEncoding = "UTF-8-BOM")

required_cols <- c(
  "effect_id", "study_id", "hedges_g", "sampling_variance_r0_70"
)
missing_cols <- setdiff(required_cols, names(dat))
if (length(missing_cols) > 0L) {
  stop("Missing required columns: ", paste(missing_cols, collapse = ", "))
}

# Frozen final-dataset checks.
stopifnot(nrow(dat) == 53L)
stopifnot(length(unique(dat$study_id)) == 28L)
stopifnot(all(is.finite(dat$hedges_g)))
stopifnot(all(is.finite(dat$sampling_variance_r0_70)))
stopifnot(all(dat$sampling_variance_r0_70 > 0))

dat$SE_sampling <- sqrt(dat$sampling_variance_r0_70)

out_dir <- file.path("reproduced", "robma")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

capture.output(
  {
    cat("RoBMA package version:", pkg_ver, "\n")
    cat("R version:", R.version.string, "\n")
    cat("Effects:", nrow(dat), "\n")
    cat("Unique study clusters:", length(unique(dat$study_id)), "\n")
    cat("Median Hedges g:", median(dat$hedges_g), "\n")
    cat("Range Hedges g:", paste(range(dat$hedges_g), collapse = " to "), "\n")
    cat("Primary sampling variance: sampling_variance_r0_70\n")
    cat("Seed: 20260827\n")
  },
  file = file.path(out_dir, "00_input_and_environment_check.txt")
)

fit_one <- function(rescale, label) {
  message("Fitting ", label, " ...")

  fit <- RoBMA(
    yi = hedges_g,
    sei = SE_sampling,
    measure = "SMD",
    cluster = study_id,
    model_type = "PSMA",
    rescale_priors = rescale,
    adapt = 5000,
    burnin = 5000,
    sample = 10000,
    parallel = TRUE,
    seed = 20260827,
    data = dat
  )

  saveRDS(fit, file.path(out_dir, paste0(label, "_fit.rds")))

  capture.output(
    summary(fit),
    file = file.path(out_dir, paste0(label, "_summary.txt"))
  )

  capture.output(
    summary_models(fit),
    file = file.path(out_dir, paste0(label, "_model_weights.txt"))
  )

  capture.output(
    pooled_effect(fit),
    file = file.path(out_dir, paste0(label, "_pooled_effect.txt"))
  )

  capture.output(
    pooled_effect(fit, conditional = TRUE),
    file = file.path(out_dir, paste0(label, "_pooled_effect_conditional.txt"))
  )

  capture.output(
    summary_heterogeneity(fit),
    file = file.path(out_dir, paste0(label, "_heterogeneity.txt"))
  )

  invisible(fit)
}

# Default model and prespecified prior-width sensitivity.
fit_default <- fit_one(1.0, "RoBMA_default_1x")
fit_half    <- fit_one(0.5, "RoBMA_prior_0.5x")
fit_double  <- fit_one(2.0, "RoBMA_prior_2x")

capture.output(
  sessionInfo(),
  file = file.path(out_dir, "99_sessionInfo.txt")
)

# The deposited reference summary from the reported run is retained in
# results/robma_prior_sensitivity.csv. It should be used for numerical audit
# after rerunning this script; MCMC summaries may show trivial Monte Carlo
# variation depending on the platform/parallel backend.
reference_file <- file.path("results", "robma_prior_sensitivity.csv")
if (file.exists(reference_file)) {
  file.copy(
    reference_file,
    file.path(out_dir, "reference_robma_prior_sensitivity.csv"),
    overwrite = TRUE
  )
}

cat(
  "\nFinal-dataset RoBMA rerun completed.\n",
  "Output folder: ", normalizePath(out_dir), "\n",
  "Reference summary: results/robma_prior_sensitivity.csv\n",
  sep = ""
)
