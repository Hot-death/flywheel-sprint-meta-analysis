# Analytical figure reconstruction from repository data.
# Article figures are supplied in figures/. The files created here
# reproduce the full analytical content rather than the journal typesetting.

dir.create("reproduced/figures", showWarnings = FALSE)
dir.create("reproduced/results", showWarnings = FALSE)

open_pdf_device <- function(path, width, height) {
  if (capabilities("cairo")) {
    grDevices::cairo_pdf(filename = path, width = width, height = height,
                         family = "sans", onefile = TRUE)
  } else {
    grDevices::pdf(file = path, width = width, height = height, onefile = TRUE)
  }
}

plot_safe_labels <- function(x) {
  if (capabilities("cairo")) return(x)
  y <- iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT", sub = "")
  y[is.na(y)] <- x[is.na(y)]
  y
}

# -------------------------------------------------------------------------
# Figure 1: study-selection and evidence-evolution flow
# -------------------------------------------------------------------------
flow <- read.csv(file.path("data", "search_counts.csv"),
                 stringsAsFactors = FALSE, check.names = FALSE)
names(flow) <- tolower(names(flow))

get_n <- function(label) {
  idx <- match(label, flow$element)
  if (is.na(idx)) stop("Missing Figure 1 flow element: ", label)
  value <- suppressWarnings(as.numeric(flow$value[idx]))
  if (is.na(value)) stop("Missing numeric value for Figure 1 flow element: ", label)
  value
}

required_flow_labels <- c(
  "Formal search total",
  "Duplicates removed from formal search",
  "Unique records screened (formal)",
  "Title/abstract exclusions (formal)",
  "Review-relevant records after title/abstract screening",
  "Registry/ongoing records tracked outside retrieval flow",
  "Secondary-only records not sought for primary full-text retrieval",
  "Reports sought for retrieval",
  "Reports not retrieved",
  "Full-text reports assessed",
  "Full-text reports excluded",
  "Reports retained after full-text assessment",
  "Initial primary evidence base eligible study clusters",
  "Initial primary evidence base quantitative study clusters",
  "Initial primary evidence base effect estimates",
  "Initial primary evidence base eligible nonquantitative studies",
  "Update search raw retrievals",
  "Unique update-search records after deduplication",
  "Overlap with original search corpus",
  "New non-overlapping update records screened",
  "Consensus Include records",
  "Primary standing-start additions",
  "Quantitative additions from update search",
  "Eligible nonquantitative addition from update search",
  "Additional quantitative study cluster from verification",
  "Additional effect estimates from verification",
  "Final primary evidence base eligible study clusters",
  "Final primary evidence base quantitative study clusters",
  "Final primary evidence base effect estimates",
  "Final primary evidence base eligible nonquantitative studies"
)
invisible(vapply(required_flow_labels, get_n, numeric(1)))

open_pdf_device(file.path("reproduced/figures", "figure_1_flow.pdf"), 15, 13)
par(mar = c(0.3, 0.3, 0.3, 0.3))
plot.new()
plot.window(xlim = c(0, 15), ylim = c(0, 13))

box_text <- function(x, y, w, h, txt, cex = 0.64, font = 1, fill = "white") {
  rect(x - w/2, y - h/2, x + w/2, y + h/2,
       col = fill, border = "grey45", xpd = NA)
  text(x, y, txt, cex = cex, font = font, xpd = NA)
}
arrow_down <- function(x, y1, y2) {
  if (y2 >= y1) stop("Figure 1 downward arrow has non-downward coordinates")
  arrows(x, y1, x, y2, length = 0.065, col = "grey45", xpd = NA)
}
arrow_right <- function(x1, x2, y) {
  if (x2 <= x1) stop("Figure 1 rightward arrow has non-rightward coordinates")
  arrows(x1, y, x2, y, length = 0.065, col = "grey45", xpd = NA)
}

# Geometry is intentionally separated to avoid box overlap at PDF render scale.
formal_x <- 2.25; formal_w <- 3.80
formal_side_x <- 5.60; formal_side_w <- 2.40
update_x <- 10.15; update_w <- 3.80
update_side_x <- 13.65; update_side_w <- 2.40

# Formal-search branch
box_text(formal_x, 12.35, formal_w, 0.62,
         "Formal five-database search\n26 August 2026",
         font = 2, fill = "grey96")
box_text(formal_x, 11.28, formal_w, 1.12,
         paste0("Records identified through database searching\nn = ", get_n("Formal search total"),
                "\nPubMed/MEDLINE 77; Embase 72; Scopus 112",
                "\nWeb of Science Core Collection 141; SPORTDiscus 65"), cex = 0.60)
box_text(formal_side_x, 11.28, formal_side_w, 0.78,
         paste0("Duplicates removed\nn = ", get_n("Duplicates removed from formal search")), cex = 0.61)
arrow_right(formal_x + formal_w/2, formal_side_x - formal_side_w/2, 11.28)

box_text(formal_x, 10.00, formal_w, 0.78,
         paste0("Unique records screened\nn = ", get_n("Unique records screened (formal)")))
box_text(formal_side_x, 10.00, formal_side_w, 0.88,
         paste0("Records excluded at\ntitle/abstract screening\nn = ", get_n("Title/abstract exclusions (formal)")), cex = 0.59)
arrow_down(formal_x, 10.72, 10.40)
arrow_right(formal_x + formal_w/2, formal_side_x - formal_side_w/2, 10.00)

box_text(formal_x, 8.70, formal_w, 1.00,
         paste0("Review-relevant records after\ntitle/abstract screening\nn = ",
                get_n("Review-relevant records after title/abstract screening")), cex = 0.61)
box_text(formal_side_x, 9.00, formal_side_w, 0.86,
         paste0("Registry/ongoing records\ntracked outside retrieval flow\nn = ",
                get_n("Registry/ongoing records tracked outside retrieval flow")), cex = 0.56)
box_text(formal_side_x, 8.10, formal_side_w, 0.80,
         paste0("Secondary-only records not sought\nfor primary full-text retrieval\nn = ",
                get_n("Secondary-only records not sought for primary full-text retrieval")), cex = 0.54)
arrow_down(formal_x, 9.61, 9.20)
arrow_right(formal_x + formal_w/2, formal_side_x - formal_side_w/2, 9.00)
arrow_right(formal_x + formal_w/2, formal_side_x - formal_side_w/2, 8.30)

box_text(formal_x, 7.20, formal_w, 0.78,
         paste0("Reports sought for retrieval\nn = ", get_n("Reports sought for retrieval")))
box_text(formal_side_x, 7.20, formal_side_w, 0.78,
         paste0("Reports not retrieved\nn = ", get_n("Reports not retrieved")), cex = 0.60)
arrow_down(formal_x, 8.18, 7.60)
arrow_right(formal_x + formal_w/2, formal_side_x - formal_side_w/2, 7.20)

box_text(formal_x, 6.02, formal_w, 0.82,
         paste0("Full-text reports assessed for eligibility\nn = ", get_n("Full-text reports assessed")), cex = 0.61)
box_text(formal_side_x, 6.02, formal_side_w, 1.08,
         paste0("Full-text reports excluded\nn = ", get_n("Full-text reports excluded"),
                "\n200-m test with changes of direction\nevery 20 m"), cex = 0.54)
arrow_down(formal_x, 6.81, 6.43)
arrow_right(formal_x + formal_w/2, formal_side_x - formal_side_w/2, 6.02)

box_text(formal_x, 4.92, formal_w, 0.78,
         paste0("Reports retained after full-text assessment\nn = ",
                get_n("Reports retained after full-text assessment")), cex = 0.61)
box_text(formal_x, 4.05, formal_w, 0.58,
         "Study-family linkage and sprint-outcome classification", cex = 0.60)
arrow_down(formal_x, 5.61, 5.31)
arrow_down(formal_x, 4.53, 4.34)

box_text(formal_x, 3.00, formal_w, 1.25,
         paste0("Initial primary evidence base\n",
                get_n("Initial primary evidence base eligible study clusters"), " eligible study clusters\n",
                get_n("Initial primary evidence base quantitative study clusters"), " quantitative study clusters\n",
                get_n("Initial primary evidence base effect estimates"), " effect estimates\n",
                get_n("Initial primary evidence base eligible nonquantitative studies"), " nonquantitative study clusters"), cex = 0.59)
arrow_down(formal_x, 3.76, 3.00 + 1.25/2)

# Update-search branch
box_text(update_x, 12.35, update_w, 0.62,
         "High-sensitivity update search\n1 September 2026",
         font = 2, fill = "grey96")
box_text(update_x, 11.28, update_w, 0.92,
         paste0("Records identified in high-sensitivity update\nn = ", get_n("Update search raw retrievals")), cex = 0.61)
box_text(update_x, 10.08, update_w, 0.92,
         paste0("Unique update-search records after deduplication\nn = ",
                get_n("Unique update-search records after deduplication")), cex = 0.60)
box_text(update_side_x, 10.08, update_side_w, 0.92,
         paste0("Overlap with original\nsearch corpus\nn = ", get_n("Overlap with original search corpus")), cex = 0.58)
arrow_down(update_x, 10.82, 10.54)
arrow_right(update_x + update_w/2, update_side_x - update_side_w/2, 10.08)

box_text(update_x, 8.78, update_w, 0.92,
         paste0("New non-overlapping update records screened\nn = ",
                get_n("New non-overlapping update records screened")), cex = 0.60)
box_text(update_side_x, 8.78, update_side_w, 1.02,
         "Other update classifications\nSecondary evidence = 10\nExcluded = 706", cex = 0.58)
arrow_down(update_x, 9.62, 9.24)
arrow_right(update_x + update_w/2, update_side_x - update_side_w/2, 8.78)

box_text(update_x, 7.48, update_w, 0.76,
         paste0("Consensus Include records\nn = ", get_n("Consensus Include records")))
arrow_down(update_x, 8.32, 7.86)
box_text(update_x, 6.38, update_w, 0.72,
         "Source-level review and\nsprint-outcome classification", cex = 0.62)
box_text(update_side_x, 6.38, update_side_w, 1.05,
         "Secondary sprint evidence\n2 studies\n(flying / maximum-speed outcomes)", cex = 0.56)
arrow_down(update_x, 7.10, 6.74)
arrow_right(update_x + update_w/2, update_side_x - update_side_w/2, 6.38)

box_text(update_x, 5.25, update_w, 0.76,
         paste0("Primary standing-start additions\n", get_n("Primary standing-start additions"), " study clusters"), cex = 0.62)
arrow_down(update_x, 6.00, 5.63)
box_text(update_x, 4.05, update_w, 1.10,
         paste0("Quantitative additions\n", get_n("Quantitative additions from update search"), " study clusters / 3 effect estimates\n",
                "Eligible nonquantitative addition\n", get_n("Eligible nonquantitative addition from update search"), " study cluster"), cex = 0.58)
arrow_down(update_x, 4.87, 4.60)

# Verification/recovery branch, separated from the initial evidence box
recovery_x <- 6.15; recovery_w <- 3.35
box_text(recovery_x, 3.18, recovery_w, 1.22,
         "Published-data recovery\nRaya-González et al. (2021a)\nRestored to quantitative synthesis\n+1 quantitative study cluster / +3 effect estimates",
         cex = 0.55, fill = "grey96")
box_text(recovery_x, 1.82, recovery_w, 1.20,
         "Additional published-data and contrast recovery\nSabido et al. (2017) added to quantitative synthesis\nStojanović et al. (2021) ×2; Sagelv et al. (2020) ×1\n+1 quantitative study cluster / +4 effect estimates",
         cex = 0.53, fill = "grey96")
arrow_right(formal_x + formal_w/2, recovery_x - recovery_w/2, 3.18)
arrow_down(recovery_x, 2.57, 2.42)

# Final merged evidence base
box_text(7.50, 0.55, 10.0, 0.88,
         paste0("Final primary standing-start evidence base\n",
                get_n("Final primary evidence base eligible study clusters"), " eligible study clusters; ",
                get_n("Final primary evidence base quantitative study clusters"), " quantitative study clusters; ",
                get_n("Final primary evidence base effect estimates"), " effect estimates; ",
                get_n("Final primary evidence base eligible nonquantitative studies"), " nonquantitative study clusters"),
         font = 2, cex = 0.61, fill = "grey94")
arrow_down(recovery_x, 1.20, 0.99)
arrow_down(update_x, 3.50, 0.99)
dev.off()

# -------------------------------------------------------------------------
# Figure 2: effect-level forest plot with pooled CR2 CI and prediction interval
# -------------------------------------------------------------------------
dat <- read.csv(file.path("data", "effects.csv"),
                stringsAsFactors = FALSE, check.names = FALSE, fileEncoding = "UTF-8-BOM")
primary <- read.csv(file.path("reproduced/results", "primary_model.csv"),
                    stringsAsFactors = FALSE, check.names = FALSE)

stopifnot(nrow(dat) == 53, nrow(primary) >= 1)

open_pdf_device(file.path("reproduced/figures", "figure_2_effects.pdf"), 10.5, 13.5)
par(mar = c(4.5, 18, 2, 2))
y <- rev(seq_len(nrow(dat))) + 3
xmin <- min(c(dat$ci_lower_conventional, primary$pi_lower), na.rm = TRUE)
xmax <- max(c(dat$ci_upper_conventional, primary$pi_upper), na.rm = TRUE)
plot(dat$hedges_g, y, xlim = c(xmin, xmax), ylim = c(0.2, max(y) + 0.8),
     pch = 15, yaxt = "n", ylab = "", xlab = "Hedges g", bty = "n")
abline(v = 0, lty = 2, col = "grey55")
segments(dat$ci_lower_conventional, y, dat$ci_upper_conventional, y, col = "grey40")
points(dat$hedges_g, y, pch = 15, cex = 0.65)
labels <- paste0(dat$study, " | ", dat$contrast, " | ", dat$distance_m, " m | ",
                 ifelse(dat$comparator_class == "active_non_FRT", "Active non-FRT", "Passive/usual"))
axis(2, at = y, labels = plot_safe_labels(labels), las = 1, cex.axis = 0.47)

# pooled primary model: CR2 CI shown as horizontal line with diamond centred on g
est <- primary$estimate[1]
lo <- primary$ci_lower[1]
hi <- primary$ci_upper[1]
plo <- primary$pi_lower[1]
phi <- primary$pi_upper[1]
pooled_y <- 1.95
pi_y <- 0.95
segments(lo, pooled_y, hi, pooled_y, lwd = 1.2)
polygon(c(lo, est, hi, est),
        c(pooled_y, pooled_y + 0.28, pooled_y, pooled_y - 0.28),
        col = "grey45", border = "black")
segments(plo, pi_y, phi, pi_y, lwd = 1.5)
segments(c(plo, phi), c(pi_y - 0.10, pi_y - 0.10),
         c(plo, phi), c(pi_y + 0.10, pi_y + 0.10), lwd = 1.0)
text(xmin, pooled_y, "Pooled primary model (CR2 95% CI)", pos = 4, cex = 0.62)
text(xmin, pi_y, "95% prediction interval", pos = 4, cex = 0.62)
text(est, pooled_y + 0.52,
     sprintf("%.3f [%.3f, %.3f]", est, lo, hi), cex = 0.60)
text((plo + phi) / 2, pi_y - 0.42,
     sprintf("[%.3f, %.3f]", plo, phi), cex = 0.60)
dev.off()

# -------------------------------------------------------------------------
# Figure S1: covariance-sensitivity pooled effects and heterogeneity/intervals
# -------------------------------------------------------------------------
files <- c(
  Primary = "primary_covariance_scenarios.csv",
  `RCT only` = "rct_covariance_scenarios.csv",
  `Risk-of-bias restricted` = "rob_restricted_covariance_scenarios.csv"
)
sc <- lapply(names(files), function(label) {
  d <- read.csv(file.path("reproduced/results", files[[label]]),
                stringsAsFactors = FALSE, check.names = FALSE)
  main <- d[abs(d$r_prepost - 0.70) < 1e-9 & abs(d$rho - 0.70) < 1e-9, ][1, ]
  data.frame(
    Analysis = label,
    Main_correlation_scenario_g = main$estimate,
    Sensitivity_min_g = min(d$estimate),
    Sensitivity_max_g = max(d$estimate),
    I2_min_percent = min(d$generalized_I2),
    I2_max_percent = max(d$generalized_I2),
    PI_included_zero_n_of_16 = sum(d$pi_lower <= 0 & d$pi_upper >= 0),
    CR2_CI_excluded_zero_n_of_16 = sum(d$ci_lower > 0 | d$ci_upper < 0)
  )
})
sc <- do.call(rbind, sc)
write.csv(sc[, 1:4], file.path("reproduced/results", "figure_s1_panel_a_summary.csv"), row.names = FALSE)
write.csv(sc[, c(1, 5:8)], file.path("reproduced/results", "figure_s1_panel_b_summary.csv"), row.names = FALSE)

open_pdf_device(file.path("reproduced/figures", "figure_s1_covariance.pdf"), 11.5, 4.8)
layout(matrix(c(1, 2), 1, 2), widths = c(1.15, 1.85))

# Panel A
par(mar = c(4.5, 8.5, 2.3, 1.0))
yy <- rev(seq_len(nrow(sc)))
plot(sc$Main_correlation_scenario_g, yy,
     xlim = range(c(sc$Sensitivity_min_g, sc$Sensitivity_max_g)),
     ylim = c(0.5, nrow(sc) + 0.5), pch = 15, yaxt = "n", ylab = "",
     xlab = "Pooled Hedges g", bty = "n", main = "A  Pooled effect")
segments(sc$Sensitivity_min_g, yy, sc$Sensitivity_max_g, yy, lwd = 1.4)
axis(2, at = yy, labels = sc$Analysis, las = 1, cex.axis = 0.75)
for (i in seq_len(nrow(sc))) {
  text(sc$Main_correlation_scenario_g[i], yy[i] + 0.23,
       sprintf("%.3f", sc$Main_correlation_scenario_g[i]), cex = 0.68)
}

# Panel B
par(mar = c(4.2, 1.0, 2.5, 0.8))
plot.new()
plot.window(xlim = c(0, 5.40), ylim = c(0.30, 4.15))
title(main = "B  Heterogeneity and intervals")

# Four non-overlapping columns: analysis, generalized I2, PI classification, CR2 classification.
text(0.10, 3.62, "Analysis", adj = 0, cex = 0.72, font = 2)
text(1.78, 3.62, "Generalized I²\nrange", cex = 0.72, font = 2)
text(3.25, 3.62, "PI included\nzero", cex = 0.72, font = 2)
text(4.72, 3.62, "CR2 95% CI\nexcluded zero", cex = 0.72, font = 2)

row_y <- c(2.80, 1.88, 0.96)
analysis_labels <- c("Primary", "RCT only", "Risk-of-bias\nrestricted")
for (i in seq_len(nrow(sc))) {
  y0 <- row_y[i]
  text(0.10, y0, plot_safe_labels(analysis_labels[i]), adj = 0, cex = 0.70)

  # I2 range: bar occupies x=1.30..2.25, with the numerical range above it.
  i2_left <- 1.30
  i2_right <- 2.25
  x0 <- i2_left + (i2_right - i2_left) * sc$I2_min_percent[i] / 100
  x1 <- i2_left + (i2_right - i2_left) * sc$I2_max_percent[i] / 100
  segments(x0, y0, x1, y0, lwd = 4, col = "grey40")
  text((i2_left + i2_right)/2, y0 + 0.23,
       sprintf("%.1f–%.1f%%", sc$I2_min_percent[i], sc$I2_max_percent[i]), cex = 0.66)

  # PI included-zero proportion.
  pi_left <- 2.88; pi_right <- 3.62
  rect(pi_left, y0 - 0.11, pi_right, y0 + 0.11, border = "grey60")
  rect(pi_left, y0 - 0.11,
       pi_left + (pi_right - pi_left) * sc$PI_included_zero_n_of_16[i] / 16,
       y0 + 0.11, col = "grey45", border = NA)
  text((pi_left + pi_right)/2, y0 + 0.23,
       paste0(sc$PI_included_zero_n_of_16[i], "/16"), cex = 0.66)

  # CR2 CI excluded-zero proportion.
  cr2_left <- 4.35; cr2_right <- 5.09
  rect(cr2_left, y0 - 0.11, cr2_right, y0 + 0.11, border = "grey60")
  rect(cr2_left, y0 - 0.11,
       cr2_left + (cr2_right - cr2_left) * sc$CR2_CI_excluded_zero_n_of_16[i] / 16,
       y0 + 0.11, col = "grey45", border = NA)
  text((cr2_left + cr2_right)/2, y0 + 0.23,
       paste0(sc$CR2_CI_excluded_zero_n_of_16[i], "/16"), cex = 0.66)
}

# Compact I2 reference scale; positioned below the final row, not under other columns.
segments(1.30, 0.42, 2.25, 0.42, col = "grey40")
segments(c(1.30, 1.775, 2.25), 0.37, c(1.30, 1.775, 2.25), 0.47, col = "grey40")
text(c(1.30, 1.775, 2.25), 0.28, c("0", "50", "100"), cex = 0.58)
dev.off()

# -------------------------------------------------------------------------
# Figure 3: pooled estimates in the primary, sensitivity, and comparator analyses
# -------------------------------------------------------------------------
ms <- read.csv(file.path("reproduced/results", "main_and_sensitivity_models.csv"),
               stringsAsFactors = FALSE, check.names = FALSE)
figure3_rows <- c("Primary", "RCT only", "Risk-of-bias restricted",
                  "Excluding start >= 1 m behind first gate",
                  "Active non-FRT comparator", "Passive/usual comparator")
f3 <- ms[match(figure3_rows, ms$analysis), ]
stopifnot(!any(is.na(f3$estimate)))
write.csv(f3[, c("analysis", "effects", "study_clusters", "estimate", "ci_lower", "ci_upper",
                 "pi_lower", "pi_upper")],
          file.path("reproduced/results", "figure_3_summary.csv"), row.names = FALSE)

open_pdf_device(file.path("reproduced/figures", "figure_3_summary.pdf"), 9, 4.2)
par(mar = c(4.5, 17, 1, 6))
yy <- rev(seq_len(nrow(f3)))
plot(NA, xlim = c(-0.8, 1.2), ylim = c(0.5, nrow(f3) + 0.5), yaxt = "n", ylab = "",
     xlab = "Hedges g", bty = "n")
abline(v = 0, col = "grey40")
segments(f3$pi_lower, yy, f3$pi_upper, yy, col = "grey55")
segments(f3$pi_lower, yy - 0.12, f3$pi_lower, yy + 0.12, col = "grey55")
segments(f3$pi_upper, yy - 0.12, f3$pi_upper, yy + 0.12, col = "grey55")
segments(f3$ci_lower, yy, f3$ci_upper, yy, lwd = 4, lend = 1)
points(f3$estimate, yy, pch = c(23, rep(22, nrow(f3) - 1)),
       bg = c("black", rep("white", nrow(f3) - 1)), cex = c(1.8, rep(1.3, nrow(f3) - 1)))
axis(2, at = yy, labels = f3$analysis, las = 1, cex.axis = 0.8, tick = FALSE)
mtext(paste0(f3$effects, " / ", f3$study_clusters), side = 4, at = yy, las = 1,
      line = 1, cex = 0.75)
legend("bottomright", legend = c("CR2 95% confidence interval", "95% prediction interval"),
       lwd = c(4, 1), col = c("black", "grey55"), bty = "n", cex = 0.7, inset = c(0, -0.02))
dev.off()

# -------------------------------------------------------------------------
# Figure S2: funnel plot of the 53 effects (sampling variance with r = 0.70)
# -------------------------------------------------------------------------
primary <- read.csv(file.path("reproduced/results", "primary_model.csv"),
                    stringsAsFactors = FALSE, check.names = FALSE)
se <- sqrt(dat$sampling_variance_r0_70)
smax <- max(se) * 1.05
est <- primary$estimate[1]
open_pdf_device(file.path("reproduced/figures", "figure_s2_funnel.pdf"), 6.5, 6)
par(mar = c(4.5, 4.5, 1, 1))
plot(dat$hedges_g, se, ylim = c(smax, 0),
     xlim = range(c(dat$hedges_g, est - 1.96 * smax, est + 1.96 * smax)),
     pch = ifelse(dat$comparator_class == "active_non_FRT", 15, 0),
     xlab = "Hedges g", ylab = "Standard error", bty = "n")
abline(v = est)
lines(est - 1.96 * c(0, smax), c(0, smax), lty = 2)
lines(est + 1.96 * c(0, smax), c(0, smax), lty = 2)
legend("bottomright", legend = c("Active non-FRT comparator", "Passive/usual comparator"),
       pch = c(15, 0), bty = "n", cex = 0.8)
dev.off()
