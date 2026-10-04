suppressPackageStartupMessages({
  library(metafor)
  library(clubSandwich)
})

read_effects <- function(path = file.path("data", "effects.csv")) {
  dat <- read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                  fileEncoding = "UTF-8-BOM")
  dat$effect_id <- factor(dat$effect_id, levels = dat$effect_id)
  dat$study_id <- factor(dat$study_id, levels = unique(dat$study_id))
  dat
}

morris_vi <- function(g, n1, n0, r_prepost) {
  df <- n1 + n0 - 2
  A <- (n1 + n0) / (n1 * n0)
  cp <- 1 - 3 / (4 * df - 1)
  2 * cp^2 * (1 - r_prepost) * A * (df / (df - 2)) *
    (1 + g^2 / (2 * (1 - r_prepost) * A)) - g^2
}

make_V <- function(dat, r_prepost = 0.70, rho = 0.70) {
  vi <- morris_vi(dat$hedges_g, dat$n_frt, dat$n_comparator, r_prepost)
  metafor::vcalc(
    vi = vi, cluster = dat$study_id, obs = dat$outcome_id,
    grp1 = dat$arm_frt, grp2 = dat$arm_comparator,
    w1 = dat$n_frt, w2 = dat$n_comparator, data = dat,
    rho = rho, checkpd = TRUE, nearpd = FALSE
  )
}

generalized_I2 <- function(V, X, tau2_total) {
  W <- solve(V)
  B <- solve(t(X) %*% W %*% X)
  P <- W - W %*% X %*% B %*% t(X) %*% W
  v_typ <- (nrow(V) - ncol(X)) / sum(diag(P))
  100 * tau2_total / (tau2_total + v_typ)
}

fit_model <- function(dat, V, mods = NULL) {
  if (is.null(mods)) {
    fit <- metafor::rma.mv(yi = dat$hedges_g, V = V,
      random = ~ 1 | study_id/effect_id, data = dat, method = "REML")
  } else {
    fit <- metafor::rma.mv(yi = dat$hedges_g, V = V, mods = mods,
      random = ~ 1 | study_id/effect_id, data = dat, method = "REML")
  }
  V_CR2 <- clubSandwich::vcovCR(fit, cluster = dat$study_id, type = "CR2")
  test <- as.data.frame(clubSandwich::coef_test(fit, vcov = V_CR2, test = "Satterthwaite"))
  list(fit = fit, test = test, V = V)
}

extract_col <- function(df, candidates) {
  hit <- candidates[candidates %in% names(df)]
  if (length(hit) == 0) stop("Expected coefficient-test column not found.")
  df[[hit[1]]]
}

primary_summary <- function(obj, dat) {
  fit <- obj$fit; test <- obj$test
  est <- as.numeric(coef(fit)[1]); model_se <- sqrt(vcov(fit)[1, 1])
  cr2_se <- extract_col(test, c("SE"))[1]
  df_satt <- extract_col(test, c("df_Satt", "df", "d.f. (Satt)"))[1]
  p_satt <- extract_col(test, c("p_Satt", "p", "p-val (Satt)"))[1]
  K <- length(unique(dat$study_id)); pi_crit <- qt(0.975, df = K - 2)
  pi_half <- pi_crit * sqrt(model_se^2 + sum(fit$sigma2))
  X <- fit$X; if (is.null(X)) X <- matrix(1, nrow(dat), 1)
  data.frame(
    effects = nrow(dat), study_clusters = K, estimate = est, cr2_se = cr2_se,
    df = df_satt, ci_lower = est - qt(0.975, df_satt) * cr2_se,
    ci_upper = est + qt(0.975, df_satt) * cr2_se, p_value = p_satt,
    pi_lower = est - pi_half, pi_upper = est + pi_half,
    generalized_I2 = generalized_I2(obj$V, X, sum(fit$sigma2))
  )
}

term_summary <- function(obj, term_index, label, scale) {
  test <- obj$test; beta <- as.numeric(coef(obj$fit)[term_index])
  se <- extract_col(test, c("SE"))[term_index]
  df <- extract_col(test, c("df_Satt", "df", "d.f. (Satt)"))[term_index]
  p <- extract_col(test, c("p_Satt", "p", "p-val (Satt)"))[term_index]
  data.frame(Moderator=label, Comparison_scale=scale, beta=beta, CR2_SE=se, df=df,
    CI_lower=beta-qt(0.975,df)*se, CI_upper=beta+qt(0.975,df)*se, p_value=p,
    check.names=FALSE)
}
