# Flywheel sprint meta-analysis: source-to-effect reconstruction bridge
# v1.8 patch
#
# Reconstructs all 53 primary standing-start effects from the public arm/source
# inputs and validates them against the frozen analytical effect layer.
#
# Main estimator:
# - Morris controlled pretest-posttest standardized effect
# - pooled baseline SD
# - Hedges small-sample correction
# - r_prepost = 0.70
# - positive g favors FRT for sprint-time outcomes
#
# IMPORTANT: the frozen analytical layer contains a historical precision bridge:
# FE001-FE049: reconstructed g rounded to 3 decimals, then vi recomputed.
# FE050-FE053: full-precision reconstructed g retained, then vi recomputed.
# This script preserves that rule solely to reproduce the already-frozen
# manuscript/figure analysis exactly; it does not alter any scientific input.

options(stringsAsFactors = FALSE)

resolve_root <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
  if (length(file_arg)) {
    return(normalizePath(file.path(dirname(file_arg[1]), ".."), winslash = "/", mustWork = TRUE))
  }
  normalizePath(".", winslash = "/", mustWork = TRUE)
}

root <- resolve_root()
infile <- file.path(root, "data", "arm_level_inputs_53.csv")
outdir <- file.path(root, "outputs")
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)

x <- read.csv(infile, check.names = FALSE, na.strings = c("", "NA"), fileEncoding = "UTF-8-BOM")
stopifnot(nrow(x) == 53L)
stopifnot(identical(x$Final_Order, 1:53))

r_prepost <- 0.70

use_change <- function(pre, post, supplied) {
  ifelse(!is.na(supplied), supplied, post - pre)
}

x$MeanChange_FRT_used <- use_change(x$PreMean_FRT, x$PostMean_FRT, x$MeanChange_FRT)
x$MeanChange_Comparator_used <- use_change(
  x$PreMean_Comparator, x$PostMean_Comparator, x$MeanChange_Comparator
)

required <- c(
  "n_FRT", "n_Comparator", "PreSD_FRT", "PreSD_Comparator",
  "MeanChange_FRT_used", "MeanChange_Comparator_used"
)
if (any(!complete.cases(x[, required]))) {
  bad <- x$Final_Effect_ID[!complete.cases(x[, required])]
  stop("Insufficient PPC2 inputs for: ", paste(bad, collapse = ", "))
}

x$df <- x$n_FRT + x$n_Comparator - 2
x$Pooled_SDpre_reconstructed <- sqrt(
  ((x$n_FRT - 1) * x$PreSD_FRT^2 +
   (x$n_Comparator - 1) * x$PreSD_Comparator^2) / x$df
)
x$Hedges_cP_reconstructed <- 1 - 3 / (4 * x$df - 1)

# Sprint time is lower-better. Using comparator change minus FRT change
# orients positive values in favor of FRT.
x$Hedges_g_source_precision <- x$Hedges_cP_reconstructed *
  ((x$MeanChange_Comparator_used - x$MeanChange_FRT_used) /
   x$Pooled_SDpre_reconstructed)

x$Hedges_g_analysis_reconstructed <- ifelse(
  x$Analysis_Precision_Rule == "round_g_to_3dp_then_recompute_vi",
  round(x$Hedges_g_source_precision, 3),
  x$Hedges_g_source_precision
)

A <- (x$n_FRT + x$n_Comparator) / (x$n_FRT * x$n_Comparator)

calc_vi <- function(g) {
  2 * x$Hedges_cP_reconstructed^2 * (1 - r_prepost) * A *
    (x$df / (x$df - 2)) *
    (1 + g^2 / (2 * (1 - r_prepost) * A)) - g^2
}

x$vi_source_precision <- calc_vi(x$Hedges_g_source_precision)
x$vi_analysis_reconstructed <- calc_vi(x$Hedges_g_analysis_reconstructed)

x$Delta_g_vs_frozen <- x$Hedges_g_analysis_reconstructed - x$Frozen_Hedges_g
x$Delta_vi_vs_frozen <- x$vi_analysis_reconstructed - x[["Frozen_vi_r0.70"]]

x$Validation_Status <- ifelse(
  abs(x$Delta_g_vs_frozen) < 1e-12 &
  abs(x$Delta_vi_vs_frozen) < 1e-12,
  "PASS", "CHECK"
)

keep <- c(
  "Final_Effect_ID","Final_Order","Study","Contrast","Distance_m",
  "MeanChange_FRT_used","MeanChange_Comparator_used","df",
  "Pooled_SDpre_reconstructed","Hedges_cP_reconstructed",
  "Hedges_g_source_precision","vi_source_precision","Analysis_Precision_Rule",
  "Hedges_g_analysis_reconstructed","vi_analysis_reconstructed",
  "Frozen_Hedges_g","Frozen_vi_r0.70","Delta_g_vs_frozen","Delta_vi_vs_frozen",
  "Validation_Status"
)

write.csv(
  x[, keep],
  file.path(outdir, "effect_reconstruction_validation_53.csv"),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

if (!all(x$Validation_Status == "PASS")) {
  stop("Source-to-effect validation failed. Inspect CHECK rows before analysis.")
}

message("PASS: 53/53 effects reconstructed exactly to the frozen analytical layer.")
