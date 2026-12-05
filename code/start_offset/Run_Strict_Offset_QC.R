# Run from this package directory, using R 4.5.3 / metafor 5.0-1 / clubSandwich 0.7.0 if possible.
# Historical reproduction is a hard gate. No changes to helpers, yi, vi or model settings.
options(warn=1)
source('00_helpers.R', encoding='UTF-8')
out <- paste0('Results_', format(Sys.time(), '%Y%m%d_%H%M%S'))
stopifnot(dir.create(out))
writeLines(capture.output(sessionInfo()),file.path(out,'R_sessionInfo.txt'))
paths <- c(historical='Offset_QC_Inputs_HISTORICAL.csv',strict='Offset_QC_Inputs_STRICT.csv',alt_deHoyo='Offset_QC_Inputs_ALT_deHoyo.csv')
d <- lapply(paths,read_effects)
base <- d$historical
changed_fields <- c('start_offset_class','start_offset_reported_m','nominal_offset_m','start_offset_ge_1m')
locked <- setdiff(names(base),changed_fields)
for (x in d) {
  stopifnot(identical(names(x),names(base)),nrow(x)==62L,length(unique(x$study_id))==33L,!anyDuplicated(x$effect_id),identical(x[locked],base[locked]),max(abs(x$g_full-x$hedges_g))<1e-10,max(abs(morris_vi(x$hedges_g,x$n_frt,x$n_comparator,.7)-x$sampling_variance_r0_70))<1e-10)
}
for (x in d[c('strict','alt_deHoyo')]) {
  cls <- x$start_offset_class; nm <- x$nominal_offset_m
  stopifnot(all(cls %in% c('below_1_m','at_least_1_m','unclear')),all(is.na(nm[cls=='unclear'])),all(nm[cls=='at_least_1_m']>=1),all(nm[cls=='below_1_m' & !is.na(nm)]<1),all(nm[!is.na(nm)]>=0),all(x$start_offset_ge_1m==unname(c(below_1_m='no',at_least_1_m='yes',unclear='unknown')[cls])))
}
sets <- function(x) list(Primary=rep(TRUE,nrow(x)),Exclude_ge1m=x$start_offset_class!='at_least_1_m',Known_lt1m=x$start_offset_class=='below_1_m',Offset_slope=!is.na(x$nominal_offset_m))
expected <- read.csv('Expected_Model_Counts.csv',stringsAsFactors=FALSE)
expected_ids <- read.csv('Expected_Model_Membership.csv',stringsAsFactors=FALSE)
counts <- do.call(rbind,lapply(names(d),function(coding) {
 x <- d[[coding]]; ss <- sets(x)
 do.call(rbind,lapply(names(ss),function(sc) {
  q <- x[ss[[sc]],]; e <- expected_ids[expected_ids$coding==coding & expected_ids$scenario==sc,]
  stopifnot(identical(as.character(q$effect_id),e$effect_id),identical(as.character(q$study_id),e$study_id))
  data.frame(coding=coding,scenario=sc,effects=nrow(q),study_clusters=length(unique(q$study_id)))
 }))
}))
rownames(counts)<-NULL
stopifnot(all(counts==expected))
write.csv(counts,file.path(out,'Membership_QC.csv'),row.names=FALSE)
run_one <- function(x,scenario,coding) {
 x <- droplevels(x[sets(x)[[scenario]],]); x$offset_per_0_10m <- x$nominal_offset_m*10
 V <- make_V(x,.7,.7)
 stopifnot(min(eigen(V,symmetric=TRUE,only.values=TRUE)$values)>0)
 if (scenario=='Offset_slope') {
  z <- fit_model(x,V,mods=~offset_per_0_10m)
  t <- term_summary(z,2,'Start offset','Per +0.10 m')
  res <- data.frame(effects=nrow(x),study_clusters=length(unique(x$study_id)),estimate=t$beta,cr2_se=t$CR2_SE,df=t$df,ci_lower=t$CI_lower,ci_upper=t$CI_upper,p_value=t$p_value,pi_lower=NA_real_,pi_upper=NA_real_,generalized_I2=NA_real_)
 } else {
  z <- fit_model(x,V); res <- primary_summary(z,x)
 }
 stopifnot(all(is.finite(unlist(res[c('estimate','cr2_se','df','ci_lower','ci_upper','p_value')]))),res$df>0,res$cr2_se>=0,all(is.finite(z$fit$sigma2)))
 cbind(coding=coding,scenario=scenario,res,tau2_between=z$fit$sigma2[1],tau2_within=z$fit$sigma2[2])
}
scenarios <- names(sets(base))
hist <- do.call(rbind,lapply(scenarios,function(sc) run_one(base,sc,'historical')))
write.csv(hist,file.path(out,'Historical_Reproduction.csv'),row.names=FALSE)
ref <- read.csv('Historical_Native_R_Results.csv',stringsAsFactors=FALSE)
ref <- ref[ref$input=='frozen',]; stopifnot(identical(ref$scenario,hist$scenario))
metrics <- c('estimate','cr2_se','df','ci_lower','ci_upper','p_value','pi_lower','pi_upper','generalized_I2')
tol <- ifelse(metrics=='generalized_I2',1e-4,ifelse(metrics=='df',1e-5,1e-6))
compare <- function(x,y,sc) {
 a <- as.numeric(unlist(x[metrics])); b <- as.numeric(unlist(y[metrics])); delta <- abs(a-b)
 ok <- (is.na(a)&is.na(b)) | (!is.na(a)&!is.na(b)&delta<=tol)
 data.frame(scenario=sc,metric=metrics,reproduced=a,reference=b,absolute_difference=delta,tolerance=tol,pass=ok)
}
qc <- do.call(rbind,lapply(seq_along(scenarios),function(i) compare(hist[i,],ref[i,],scenarios[i])))
pr <- read.csv('Frozen_Primary_Reference.csv')
qc <- rbind(qc,compare(hist[1,],pr,'Independent_frozen_primary_reference'))
write.csv(qc,file.path(out,'Historical_Reproduction_QC.csv'),row.names=FALSE)
stopifnot(all(qc$pass)) # hard stop before any new fits if historical reproduction fails
# Strict primary is rerun solely for identity QC; not a changed primary analysis.
new <- do.call(rbind,lapply(scenarios,function(sc) run_one(d$strict,sc,'strict')))
primary_qc <- compare(new[1,],hist[1,],'Strict_primary_identity')
write.csv(primary_qc,file.path(out,'Strict_Primary_Identity_QC.csv'),row.names=FALSE)
stopifnot(all(primary_qc$pass))
# Only de Hoyo coding is reverted here. Reuse identical primary and known <1 m rows.
stopifnot(identical(as.character(d$strict$effect_id[sets(d$strict)$Known_lt1m]),as.character(d$alt_deHoyo$effect_id[sets(d$alt_deHoyo)$Known_lt1m])))
alt <- new; alt$coding <- 'alt_deHoyo'
for(sc in c('Exclude_ge1m','Offset_slope')) alt[alt$scenario==sc,] <- run_one(d$alt_deHoyo,sc,'alt_deHoyo')
results <- rbind(hist,new,alt)
results$estimate_unit <- ifelse(results$scenario=='Offset_slope','Hedges g per +0.10 m','Hedges g')
results$fit_status <- 'fitted'; results$fit_status[results$coding=='alt_deHoyo' & results$scenario %in% c('Primary','Known_lt1m')] <- 'reused identical strict model'
write.csv(results,file.path(out,'Native_R_Offset_Results.csv'),row.names=FALSE)
writeLines(capture.output(sessionInfo()),file.path(out,'R_sessionInfo.txt'))
writeLines('PASS: membership, frozen input, historical reproduction and strict primary identity checks completed. Inspect model warnings before publication.',file.path(out,'QC_PASS.txt'))
print(results,row.names=FALSE)
cat('\nOutput:',normalizePath(out,winslash='/'),'\n')
