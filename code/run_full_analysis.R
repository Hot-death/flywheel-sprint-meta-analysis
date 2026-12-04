# Three-level random-effects models and sensitivity analyses.
# No figures; unchanged statistical model, priors, and diagnostic definitions.
options(stringsAsFactors=FALSE, warn=1, width=200)
source('00_helpers.R')
o <- 'S65_OUTPUT'; dir.create(o,showWarnings=FALSE)
write_out <- function(x,n) write.csv(x,file.path(o,paste0(n,'.csv')),row.names=FALSE)
old <- read_effects('Primary60.csv'); d <- read_effects('Primary62.csv'); ex <- read_effects('Extended66.csv')
stopifnot(nrow(old)==60,nrow(d)==62,length(unique(d$study_id))==33,nrow(ex)==66,length(unique(ex$study_id))==34,!anyDuplicated(d$effect_id),!any(d$study_id=='ST006'),sum(ex$study_id=='ST006')==4)
stopifnot(all(as.character(d$effect_id[1:60])==as.character(old$effect_id)),max(abs(d$hedges_g[1:60]-old$hedges_g))<1e-12,max(abs(morris_vi(d$hedges_g,d$n_frt,d$n_comparator,.7)-d$sampling_variance_r0_70))<1e-10)
arm <- unique(rbind(data.frame(study=as.character(d$study_id),arm=d$arm_frt,n=d$n_frt),data.frame(study=as.character(d$study_id),arm=d$arm_comparator,n=d$n_comparator)))
stopifnot(nrow(arm)==74,sum(arm$n)==858,!anyDuplicated(arm[,c('study','arm')]))
write_out(arm,'Analytic_Arms74')
sub <- function(x,i) droplevels(x[i,])
truth <- function(x) tolower(as.character(x)) %in% c('true','yes','1','t')
model <- function(x,r=.7,rho=.7){
 V <- make_V(x,r,rho); eig <- min(eigen(V,symmetric=TRUE,only.values=TRUE)$values)
 stopifnot(is.finite(eig),eig>1e-10,max(abs(diag(V)-morris_vi(x$hedges_g,x$n_frt,x$n_comparator,r)))<1e-10)
 z <- fit_model(x,V); cbind(primary_summary(z,x),tau2_between=z$fit$sigma2[1],tau2_within=z$fit$sigma2[2],Q_E=z$fit$QE,Q_E_df=nrow(x)-z$fit$p,Q_E_p=z$fit$QEp,min_eigen_V=eig)
}
ref <- read.csv('Native_Primary_Reference.csv'); b <- model(old)
metrics <- c('estimate','cr2_se','df','ci_lower','ci_upper','p_value','pi_lower','pi_upper','generalized_I2')
tol <- ifelse(metrics=='generalized_I2',1e-4,ifelse(metrics=='df',1e-5,1e-6)); err <- sapply(metrics,function(k)abs(b[[k]]-ref[[k]]))
qc <- data.frame(metric=metrics,absolute_difference=as.numeric(err),tolerance=tol,pass=as.numeric(err)<tol); write_out(qc,'Baseline60_QC');stopifnot(all(qc$pass))
# Same distance and shared control: vcalc balanced group weights imply correlation .5.
st <- sub(d,d$study_id=='ST033'); R <- cov2cor(make_V(st)); stopifnot(nrow(st)==2,abs(R[1,2]-.5)<1e-10); write_out(cbind(effect_id=as.character(st$effect_id),R),'ST033_Shared_Control_Correlation')
# Primary, historical-reference and risk-of-bias sensitivity datasets.
rct <- sub(d,truth(d$randomized_trial)); rob <- sub(d,truth(d$rob_restricted_working))
scenarios <- list(Mechanical62=d,OriginalMechanical60=old,Expanded66=ex,Mechanical_RCT_only=rct,Mechanical_RoB_restricted_working=rob,Mechanical_RoB_restricted_Korkmaz_high=sub(d,truth(d$rob_restricted_korkmaz_high_alternative)),Mechanical_RoB_restricted_without_ST033=sub(rob,rob$study_id!='ST033'),Mechanical_no_Korkmaz=sub(d,d$study_id!='P45-0088'),Expanded_no_Korkmaz=sub(ex,ex$study_id!='P45-0088'),Mechanical_known_offset_lt1m=sub(d,d$start_offset_ge_1m=='no'),Active_comparator_only=sub(d,d$comparator_class=='active_non_FRT'),Passive_usual_comparator_only=sub(d,d$comparator_class=='passive_or_usual'),Exclude_60m=sub(d,d$distance_m!=60),Exclude_documented_offset_ge1m=sub(d,d$start_offset_ge_1m!='yes'))
# Source conflict scenario: replace both Table 7 derived effects with reported Table 3 summary effects, never combine sources.
t3 <- read.csv('ST033_Table3_Sensitivity.csv'); a <- d; i<-match(t3$effect_id,as.character(a$effect_id));stopifnot(!anyNA(i)); a$hedges_g[i]<-t3$hedges_g; a$sampling_variance_r0_70[i]<-t3$sampling_variance_r0_70;scenarios$ST033_Table3_aggregate_sensitivity<-a
write_out(do.call(rbind,lapply(names(scenarios),function(n){cat('Model:',n,'\n');cbind(scenario=n,model(scenarios[[n]]))})),'Native_Main_and_Sensitivity')
status <- data.frame(module=character(),status=character(),detail=character())
record <- function(n,s,detail=''){status<<-rbind(status,data.frame(module=n,status=s,detail=detail));write_out(status,'Module_Status')}
optional <- function(n,fn){tryCatch({write_out(fn(),n);record(n,'PASS')},error=function(e){record(n,'FAIL',conditionMessage(e));message(n,': ',conditionMessage(e))})}
grid <- expand.grid(r_prepost=c(.3,.5,.7,.9),rho=c(.3,.5,.7,.9))
for(n in c('Primary','RCT','RoB_restricted')){x<-switch(n,Primary=d,RCT=rct,RoB_restricted=rob);optional(paste0(n,'_Grid16'),function()do.call(rbind,lapply(seq_len(nrow(grid)),function(i)cbind(grid[i,],model(x,grid$r_prepost[i],grid$rho[i])))))}
optional('LOO33',function()do.call(rbind,lapply(unique(as.character(d$study_id)),function(s)cbind(omitted_study_id=s,model(sub(d,d$study_id!=s))))))
optional('Moderators',function(){x<-d;x$distance_10m<-x$distance_m/10;x$passive_comparator<-as.integer(x$comparator_class=='passive_or_usual'); avg<-ave(x$distance_m,x$study_id,FUN=mean); x$between_distance_10m<-avg/10;x$within_distance_10m<-(x$distance_m-avg)/10;V<-make_V(x);a<-fit_model(x,V,mods=~distance_10m);b<-fit_model(x,V,mods=~between_distance_10m+within_distance_10m);c<-fit_model(x,V,mods=~passive_comparator);rbind(term_summary(a,2,'Sprint distance','Single slope per +10 m'),term_summary(b,2,'Between-study distance','Study mean per +10 m'),term_summary(b,3,'Within-study distance','Centered distance per +10 m'),term_summary(c,2,'Comparator type','Passive/usual - active non-FRT'))})
optional('Bias_Diagnostics',function(){x<-d;V<-make_V(x);x$smd_precision_predictor<-sqrt(1/x$n_frt+1/x$n_comparator);x$egger_se<-sqrt(morris_vi(x$hedges_g,x$n_frt,x$n_comparator,.7));x$peese_vi<-x$egger_se^2;s<-fit_model(x,V,mods=~smd_precision_predictor);e<-fit_model(x,V,mods=~egger_se);p<-fit_model(x,V,mods=~peese_vi);rbind(term_summary(s,2,'SMD-aware asymmetry slope','Exploratory'),term_summary(e,2,'Conventional Egger slope','Exploratory'),term_summary(e,1,'PET adjusted intercept','Exploratory'),term_summary(p,1,'PEESE adjusted intercept','Exploratory'))})
optional('Effect_Influence62',function(){f<-fit_model(d,make_V(d))$fit;rs<-stats::rstudent(f);cd<-stats::cooks.distance(f);stopifnot(length(rs$z)==62,length(cd)==62);data.frame(effect_id=as.character(d$effect_id),study_id=as.character(d$study_id),studentized_residual=as.numeric(rs$z),cooks_distance=as.numeric(cd))})
writeLines(capture.output(sessionInfo()),file.path(o,'Frequentist_sessionInfo.txt'))
cat('Frequentist outputs saved. Checking RoBMA environment.\n')
if(!requireNamespace('RoBMA',quietly=TRUE))stop('Original RoBMA environment required; preserve frequentist output.')
stopifnot(as.character(packageVersion('RoBMA'))=='4.0.0',as.character(packageVersion('BayesTools'))=='0.3.0')
library(RoBMA)
dat <- read.csv('RoBMA62_input.csv',check.names=FALSE); m<-match(dat$Effect_ID,as.character(d$effect_id));stopifnot(nrow(dat)==62,!anyNA(m),!anyDuplicated(dat$Effect_ID),all(dat$Study_ID==as.character(d$study_id[m])),max(abs(dat$g_FRT_favorable-d$hedges_g[m]))<1e-10,max(abs(dat$vi_r0.70-d$sampling_variance_r0_70[m]))<1e-10,max(abs(dat$SE_sampling-sqrt(dat$vi_r0.70)))<1e-10)
settings<-data.frame(prior_scale=c(1,.5,2),chains=3,adapt=5000,burnin=5000,sample=50000,seed=20260827,model_type='PSMA',measure='SMD');write_out(settings,'RoBMA_settings')
for(scale in settings$prior_scale){tag<-paste0('Mechanical62_prior_',scale,'x');cat('Fitting ',tag,'\n');tryCatch({fit<-RoBMA(yi=g_FRT_favorable,sei=SE_sampling,measure='SMD',cluster=Study_ID,model_type='PSMA',rescale_priors=scale,adapt=5000,burnin=5000,sample=50000,chains=3,parallel=TRUE,seed=20260827,data=dat);saveRDS(fit,file.path(o,paste0(tag,'_fit.rds')));capture.output(summary(fit),file=file.path(o,paste0(tag,'_summary.txt')));extras<-list(model_weights=function()summary_models(fit),pooled=function()pooled_effect(fit),conditional=function()pooled_effect(fit,conditional=TRUE),heterogeneity=function()summary_heterogeneity(fit));for(n in names(extras))tryCatch(capture.output(extras[[n]](),file=file.path(o,paste0(tag,'_',n,'.txt'))),error=function(e)writeLines(conditionMessage(e),file.path(o,paste0(tag,'_',n,'_WARNING.txt'))));record(tag,'FITTED_REVIEW_REQUIRED','Inspect convergence, BF MC error, and stability.')},error=function(e)record(tag,'FAIL',conditionMessage(e)))}
writeLines(capture.output(sessionInfo()),file.path(o,'RoBMA_sessionInfo.txt'));print(status);if(any(status$status=='FAIL'))stop('Some modules failed; archive available output and log.');cat('All requested modules returned; inspect numerical outputs and MCMC diagnostics before final sign-off.\n')
