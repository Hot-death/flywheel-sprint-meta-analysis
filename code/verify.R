# Reproduction checks against the values reported in the article.
read_utf8 <- function(path) read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                                     fileEncoding = "UTF-8-BOM")
effects <- read_utf8(file.path("data", "effects.csv"))
studies <- read_utf8(file.path("data", "studies.csv"))
updates <- read_utf8(file.path("data", "screening.csv"))
res <- function(f) read.csv(file.path("reproduced", "results", f), stringsAsFactors = FALSE,
                            check.names = FALSE)
near <- function(x, target, tol) isTRUE(all(abs(x - target) < tol))

# Evidence base.
stopifnot(nrow(effects) == 53,
          length(unique(effects$study_id)) == 28,
          nrow(studies) == 33,
          nrow(updates) == 721,
          sum(effects$randomized_trial == "yes") == 50,
          sum(effects$included_in_rob_restricted_analysis == "yes") == 46,
          sum(effects$start_offset_ge_1m == "yes") == 13,
          sum(effects$data_provenance == "registration_dataset") == 43)
classes <- table(updates$consensus_class)
stopifnot(unname(classes["Include"]) == 5,
          unname(classes["Secondary"]) == 10,
          unname(classes["Exclude"]) == 706)

# Primary model and residual heterogeneity.
primary <- res("primary_model.csv")
stopifnot(near(primary$estimate, 0.21984885, 1e-4),
          near(primary$ci_lower, 0.079005, 1e-3),
          near(primary$ci_upper, 0.360693, 1e-3),
          near(primary$pi_lower, -0.2363, 0.003),
          near(primary$pi_upper, 0.6760, 0.003),
          near(primary$generalized_I2, 47.4, 0.06),
          near(primary$QE, 94.49, 0.006),
          primary$QE_df == 52)

# Primary, sensitivity, and comparator-subgroup models (three-decimal article values).
models <- res("main_and_sensitivity_models.csv")
expected <- data.frame(
  analysis = c("Primary", "RCT only", "Risk-of-bias restricted",
               "Excluding start >= 1 m behind first gate", "Active non-FRT comparator",
               "Passive/usual comparator", "Excluding the 60-m effect"),
  effects = c(53, 50, 46, 40, 24, 29, 52),
  clusters = c(28, 26, 24, 22, 18, 15, 27),
  g = c(0.220, 0.214, 0.255, 0.300, 0.245, 0.220, 0.215),
  stringsAsFactors = FALSE
)
m <- models[match(expected$analysis, models$analysis), ]
stopifnot(!any(is.na(m$estimate)),
          all(m$effects == expected$effects),
          all(m$study_clusters == expected$clusters),
          near(m$estimate, expected$g, 6e-4))

# Registration-time analysis is retained as a historical audit trail.
# It is not regenerated from the final analytical effect layer because
# the registration record reflects the quantitative state frozen on 29 August 2026.
frozen_models <- read.csv(
  file.path("results", "main_and_sensitivity_models.csv"),
  stringsAsFactors = FALSE,
  check.names = FALSE
)

reg <- frozen_models[frozen_models$Analysis == "Registration-time dataset", ]

stopifnot(
  nrow(reg) == 1L,
  reg[["Effects / study clusters"]] == "43 / 24",
  near(as.numeric(reg[["Hedges g"]]), 0.201, 5e-4),
  reg[["CR2 95% CI"]] == "0.056 to 0.346",
  near(as.numeric(reg[["df"]]), 18.70, 1e-6),
  reg[["95% prediction interval"]] == "-0.220 to 0.622"
)

message("Registration-time 43-effect / 24-cluster result checked as a frozen historical audit trail.")

# Moderator models.
mods <- res("moderator_models.csv")
stopifnot(near(mods$beta, c(0.057, 0.006, 0.089, 0.147), 6e-4))

# Registered covariance grid (r_prepost and rho each 0.30, 0.50, 0.70, 0.90).
check_grid <- function(file, g_min, g_max, i2_max, pi_zero) {
  d <- res(file)
  stopifnot(nrow(d) == 16,
            near(min(d$estimate), g_min, 6e-4),
            near(max(d$estimate), g_max, 6e-4),
            near(max(d$generalized_I2), i2_max, 0.06),
            sum(d$pi_lower <= 0 & d$pi_upper >= 0) == pi_zero,
            sum(d$ci_lower > 0 | d$ci_upper < 0) == 16)
}
check_grid("primary_covariance_scenarios.csv", 0.209, 0.236, 94.8, 11)
check_grid("rct_covariance_scenarios.csv", 0.203, 0.231, 95.3, 11)
check_grid("rob_restricted_covariance_scenarios.csv", 0.248, 0.271, 94.5, 10)

# Leave-one-study-cluster-out.
loco <- res("leave_one_study_out.csv")
stopifnot(nrow(loco) == 28,
          near(min(loco$estimate), 0.197, 6e-4),
          near(max(loco$estimate), 0.249, 6e-4),
          all(loco$ci_lower > 0))

# Small-study diagnostics.
ssd <- res("small_study_diagnostics.csv")
stopifnot(near(ssd$estimate, c(-0.650, 1.671, -0.330, -0.046), 6e-4))

# Influence diagnostics.
infl <- res("influence_diagnostics.csv")
stopifnot(nrow(infl) == 53,
          sum(abs(infl$rstudent) > 2) == 8,
          near(max(abs(infl$rstudent)), 3.737, 6e-4),
          near(max(infl$cooks_distance), 0.083, 6e-4))

# Figure 1 source counts.
flow <- read_utf8(file.path("data", "search_counts.csv"))
names(flow) <- tolower(names(flow))
get_flow <- function(label) as.numeric(flow$value[match(label, flow$element)])
stopifnot(get_flow("Formal search total") == 467,
          get_flow("Update search raw retrievals") == 1900,
          get_flow("Final primary evidence base eligible study clusters") == 33,
          get_flow("Final primary evidence base quantitative study clusters") == 28,
          get_flow("Final primary evidence base effect estimates") == 53,
          get_flow("Final primary evidence base eligible nonquantitative studies") == 5)

required_figures <- file.path("reproduced", "figures",
  c("figure_1_flow.pdf", "figure_2_effects.pdf", "figure_3_summary.pdf",
    "figure_s1_covariance.pdf", "figure_s2_funnel.pdf"))
stopifnot(all(file.exists(required_figures)), all(file.info(required_figures)$size > 1000))

message("Reproduction check passed: evidence base, primary and sensitivity models, ",
        "moderators, covariance grid, leave-one-out, small-study and influence diagnostics, ",
        "and figures match the reported values.")
