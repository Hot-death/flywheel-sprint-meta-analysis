source(file.path("R", "00_helpers.R"))
dir.create("reproduced_outputs", showWarnings = FALSE)
dat <- read_effects(); V_main <- make_V(dat,.70,.70)

dat$distance_10m <- dat$distance_m/10
distance_fit <- fit_model(dat,V_main,mods=~distance_10m)
dat$passive_comparator <- as.integer(dat$comparator_class=="passive_or_usual")
comparator_fit <- fit_model(dat,V_main,mods=~passive_comparator)
study_mean <- ave(dat$distance_m,dat$study_id,FUN=mean)
dat$between_distance_10m <- study_mean/10
dat$within_distance_10m <- (dat$distance_m-study_mean)/10
distance_wb_fit <- fit_model(dat,V_main,mods=~between_distance_10m+within_distance_10m)
mods <- rbind(
  term_summary(distance_fit,2,"Sprint distance","Single slope per +10 m"),
  term_summary(distance_wb_fit,2,"Between-study distance","Study mean per +10 m"),
  term_summary(distance_wb_fit,3,"Within-study distance","Centered distance per +10 m"),
  term_summary(comparator_fit,2,"Comparator type","Passive/usual - active non-FRT")
)
write.csv(mods,file.path("reproduced_outputs","moderator_models.csv"),row.names=FALSE)

start <- dat[dat$start_offset_ge_1m=="no",]
write.csv(primary_summary(fit_model(start,make_V(start,.70,.70)),start),file.path("reproduced_outputs","start_position_sensitivity.csv"),row.names=FALSE)

run_scenarios <- function(d,label) {
  grid <- expand.grid(r_prepost=c(.50,.60,.70,.80),rho=c(.30,.50,.70,.90))
  out <- lapply(seq_len(nrow(grid)), function(i) {
    f <- fit_model(d,make_V(d,grid$r_prepost[i],grid$rho[i]))
    cbind(analysis=label,r_prepost=grid$r_prepost[i],rho=grid$rho[i],primary_summary(f,d))
  })
  do.call(rbind,out)
}
write.csv(run_scenarios(dat,"Primary"),file.path("reproduced_outputs","primary_covariance_scenarios.csv"),row.names=FALSE)
write.csv(run_scenarios(dat[dat$randomized_trial=="yes",],"RCT only"),file.path("reproduced_outputs","rct_covariance_scenarios.csv"),row.names=FALSE)
write.csv(run_scenarios(dat[dat$included_in_rob_restricted_analysis=="yes",],"Risk-of-bias restricted"),file.path("reproduced_outputs","rob_restricted_covariance_scenarios.csv"),row.names=FALSE)

studies <- levels(droplevels(dat$study_id))
loco <- lapply(studies,function(s){d<-dat[dat$study_id!=s,];cbind(omitted_study_id=s,primary_summary(fit_model(d,make_V(d,.70,.70)),d))})
write.csv(do.call(rbind,loco),file.path("reproduced_outputs","leave_one_study_out.csv"),row.names=FALSE)
