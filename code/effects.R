# Reconstruct the 53 primary standing-start sprint effects from deposited estimator inputs.
# The estimator uses pooled baseline SDs, the Hedges small-sample correction,
# r_prepost = 0.70, and positive values oriented in favor of flywheel training.
# A documented precision rule is retained where required to reproduce the
# analytical effect layer used in the article.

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
infile <- file.path(root, "data", "arms.csv")
outdir <- file.path(root, "reproduced")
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
  x$Precision_Rule == "three_decimal_g_then_recompute_vi",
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

x$Delta_g_vs_reference <- x$Hedges_g_analysis_reconstructed - x$Reference_Hedges_g
x$Delta_vi_vs_reference <- x$vi_analysis_reconstructed - x[["Reference_vi_r0.70"]]

x$Validation_Status <- ifelse(
  abs(x$Delta_g_vs_reference) < 1e-12 &
  abs(x$Delta_vi_vs_reference) < 1e-12,
  "PASS", "CHECK"
)

keep <- c(
  "Final_Effect_ID","Final_Order","Study","Contrast","Distance_m",
  "MeanChange_FRT_used","MeanChange_Comparator_used","df",
  "Pooled_SDpre_reconstructed","Hedges_cP_reconstructed",
  "Hedges_g_source_precision","vi_source_precision","Precision_Rule",
  "Hedges_g_analysis_reconstructed","vi_analysis_reconstructed",
  "Reference_Hedges_g","Reference_vi_r0.70","Delta_g_vs_reference","Delta_vi_vs_reference",
  "Validation_Status"
)

write.csv(
  x[, keep],
  file.path(outdir, "effects.csv"),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

if (!all(x$Validation_Status == "PASS")) {
  stop("Effect reconstruction did not match the reference analytical layer.")
}

message("53/53 effects reconstructed to the reference analytical layer.")
