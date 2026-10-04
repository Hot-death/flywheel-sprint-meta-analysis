source(file.path("code", "helpers.R"))
dat <- read_effects()
dir.create(file.path("reproduced", "results"), showWarnings = FALSE, recursive = TRUE)

# Primary model (r_prepost = 0.70; rho = 0.70) with the residual heterogeneity test.
primary <- fit_model(dat, make_V(dat, 0.70, 0.70))
primary_row <- primary_summary(primary, dat)
primary_row$QE <- primary$fit$QE
primary_row$QE_df <- primary$fit$k - primary$fit$p
primary_row$QE_p <- primary$fit$QEp
write.csv(primary_row, file.path("reproduced", "results", "primary_model.csv"), row.names = FALSE)

fit_subset <- function(d, label) {
  d <- droplevels(d)
  cbind(analysis = label, primary_summary(fit_model(d, make_V(d, 0.70, 0.70)), d))
}

models <- rbind(
  cbind(analysis = "Primary", primary_summary(primary, dat)),
  fit_subset(dat[dat$randomized_trial == "yes", ], "RCT only"),
  fit_subset(dat[dat$included_in_rob_restricted_analysis == "yes", ], "Risk-of-bias restricted"),
  fit_subset(dat[dat$start_offset_ge_1m == "no", ], "Excluding start >= 1 m behind first gate"),
  fit_subset(dat[dat$comparator_class == "active_non_FRT", ], "Active non-FRT comparator"),
  fit_subset(dat[dat$comparator_class == "passive_or_usual", ], "Passive/usual comparator"),
  fit_subset(dat[dat$distance_m != 60, ], "Excluding the 60-m effect")
)
write.csv(models, file.path("reproduced", "results", "main_and_sensitivity_models.csv"), row.names = FALSE)
