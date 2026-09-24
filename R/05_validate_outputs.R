effects <- read.csv(file.path("data", "effect_level_data.csv"), stringsAsFactors = FALSE)
studies <- read.csv(file.path("data", "study_characteristics.csv"), stringsAsFactors = FALSE)
updates <- read.csv(file.path("data", "update_screening_decisions.csv"), stringsAsFactors = FALSE)
primary <- read.csv(file.path("reproduced_outputs", "primary_model.csv"), stringsAsFactors = FALSE)

stopifnot(nrow(effects) == 53,
          length(unique(effects$study_id)) == 28,
          nrow(studies) == 33,
          nrow(updates) == 721)
classes <- table(updates$consensus_class)
stopifnot(unname(classes["Include"]) == 5,
          unname(classes["Secondary"]) == 10,
          unname(classes["Exclude"]) == 706)

stopifnot(abs(primary$estimate[1] - 0.21984885) < 1e-4,
          abs(primary$ci_lower[1] - 0.079005) < 1e-3,
          abs(primary$ci_upper[1] - 0.360693) < 1e-3,
          abs(primary$pi_lower[1] - (-0.2363)) < .003,
          abs(primary$pi_upper[1] - 0.6760) < .003)

validate_scenarios <- function(reference_file, reproduced_file) {
  ref <- read.csv(file.path("outputs", reference_file), check.names = FALSE)
  rep <- read.csv(file.path("reproduced_outputs", reproduced_file), check.names = FALSE)
  ref$key <- paste(ref$r_prepost, ref$rho_ES, sep = "|")
  rep$key <- paste(rep$r_prepost, rep$rho, sep = "|")
  rep <- rep[match(ref$key, rep$key), ]
  stopifnot(!any(is.na(rep$key)))
  stopifnot(max(abs(ref$g - rep$estimate)) < 1e-4,
            max(abs(ref$CI_L - rep$ci_lower)) < 1e-4,
            max(abs(ref$CI_U - rep$ci_upper)) < 1e-4,
            max(abs(ref$PI_L - rep$pi_lower)) < 2e-5,
            max(abs(ref$PI_U - rep$pi_upper)) < 2e-5)
  stopifnot(all(ref$PI_included_zero == as.integer(rep$pi_lower <= 0 & rep$pi_upper >= 0)))
  stopifnot(all(ref$CR2_CI_excluded_zero == as.integer(rep$ci_lower > 0 | rep$ci_upper < 0)))
}
validate_scenarios("primary_covariance_scenarios.csv", "primary_covariance_scenarios.csv")
validate_scenarios("rct_covariance_scenarios.csv", "rct_covariance_scenarios.csv")
validate_scenarios("rob_restricted_covariance_scenarios.csv", "rob_restricted_covariance_scenarios.csv")

# Figure-content source validation.
flow <- read.csv(file.path("data", "search_flow_counts.csv"),
                 stringsAsFactors = FALSE, check.names = FALSE)
names(flow) <- tolower(names(flow))
get_flow <- function(label) {
  idx <- match(label, flow$element)
  if (is.na(idx)) stop("Missing flow element: ", label)
  val <- suppressWarnings(as.numeric(flow$value[idx]))
  if (is.na(val)) stop("Missing flow value: ", label)
  val
}
stopifnot(get_flow("Formal search total") == 467,
          get_flow("Update search raw retrievals") == 1900,
          get_flow("Final primary evidence base eligible study clusters") == 33,
          get_flow("Final primary evidence base quantitative study clusters") == 28,
          get_flow("Final primary evidence base effect estimates") == 53,
          get_flow("Final primary evidence base eligible nonquantitative studies") == 5)

panel_a <- read.csv(file.path("reproduced_outputs", "figure3_panel_a_summary.csv"),
                    stringsAsFactors = FALSE, check.names = FALSE)
panel_b <- read.csv(file.path("reproduced_outputs", "figure3_panel_b_summary.csv"),
                    stringsAsFactors = FALSE, check.names = FALSE)
stopifnot(nrow(panel_a) == 3, nrow(panel_b) == 3)
stopifnot(all(panel_b$PI_included_zero_n_of_16 == c(13, 14, 11)))
stopifnot(all(panel_b$CR2_CI_excluded_zero_n_of_16 == c(16, 16, 16)))

required_figures <- file.path("reproduced_figures",
                              c("figure_1_flow.pdf", "figure_2_effects.pdf", "figure_3_sensitivity.pdf"))
stopifnot(all(file.exists(required_figures)))
stopifnot(all(file.info(required_figures)$size > 1000))

message("Repository validation passed: evidence-base counts, primary model, covariance-sensitivity results, figure source content, and reproduced figure files are complete within tolerance.")
