source(file.path("code", "helpers.R"))
dir.create(file.path("reproduced", "results"), showWarnings = FALSE, recursive = TRUE)
dat <- read_effects(); V <- make_V(dat, 0.70, 0.70)

extract_term <- function(obj, idx, label) {
  test <- obj$test
  beta <- as.numeric(coef(obj$fit)[idx])
  se <- extract_col(test, c("SE"))[idx]
  df <- extract_col(test, c("df_Satt", "df", "d.f. (Satt)"))[idx]
  p <- extract_col(test, c("p_Satt", "p", "p-val (Satt)"))[idx]
  data.frame(diagnostic = label, estimate = beta,
             ci_lower = beta - qt(0.975, df) * se, ci_upper = beta + qt(0.975, df) * se,
             p_value = p)
}

# Small-study diagnostics.
dat$smd_precision_predictor <- sqrt(1 / dat$n_frt + 1 / dat$n_comparator)
smd <- fit_model(dat, V, mods = ~ smd_precision_predictor)
dat$egger_se <- sqrt(morris_vi(dat$hedges_g, dat$n_frt, dat$n_comparator, 0.70))
egger <- fit_model(dat, V, mods = ~ egger_se)
dat$peese_vi <- morris_vi(dat$hedges_g, dat$n_frt, dat$n_comparator, 0.70)
peese <- fit_model(dat, V, mods = ~ peese_vi)
out <- rbind(
  extract_term(smd, 2, "SMD-aware asymmetry slope"),
  extract_term(egger, 2, "Conventional Egger slope"),
  extract_term(egger, 1, "PET adjusted intercept"),
  extract_term(peese, 1, "PEESE adjusted intercept")
)
write.csv(out, file.path("reproduced", "results", "small_study_diagnostics.csv"), row.names = FALSE)

# Effect-level influence diagnostics for the primary model (descriptive; no exclusions).
primary_fit <- fit_model(dat, V)$fit
rs <- rstudent(primary_fit)
cd <- cooks.distance(primary_fit)
influence <- data.frame(
  effect_id = as.character(dat$effect_id),
  study_id = as.character(dat$study_id),
  study = dat$study,
  rstudent = as.numeric(rs$z),
  cooks_distance = as.numeric(cd)
)
write.csv(influence, file.path("reproduced", "results", "influence_diagnostics.csv"), row.names = FALSE)
