source(file.path("R", "00_helpers.R"))
dat <- read_effects()
dir.create("reproduced_outputs", showWarnings = FALSE)
primary <- fit_model(dat, make_V(dat, 0.70, 0.70))
write.csv(primary_summary(primary, dat), file.path("reproduced_outputs", "primary_model.csv"), row.names=FALSE)

rct <- dat[dat$randomized_trial == "yes", ]
rob <- dat[dat$included_in_rob_restricted_analysis == "yes", ]
active <- dat[dat$comparator_class == "active_non_FRT", ]
passive <- dat[dat$comparator_class == "passive_or_usual", ]
models <- rbind(
  cbind(analysis="Primary", primary_summary(primary,dat)),
  cbind(analysis="RCT only", primary_summary(fit_model(rct,make_V(rct,.70,.70)),rct)),
  cbind(analysis="Risk-of-bias restricted", primary_summary(fit_model(rob,make_V(rob,.70,.70)),rob)),
  cbind(analysis="Active non-FRT comparator", primary_summary(fit_model(active,make_V(active,.70,.70)),active)),
  cbind(analysis="Passive/usual comparator", primary_summary(fit_model(passive,make_V(passive,.70,.70)),passive))
)
write.csv(models,file.path("reproduced_outputs","main_and_sensitivity_models.csv"),row.names=FALSE)
