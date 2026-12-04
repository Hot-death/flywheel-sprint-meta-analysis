# Run from the extracted repository root in RStudio. Reference files are not overwritten.
local({
  root <- normalizePath(getwd(), winslash="/", mustWork=TRUE)
  stopifnot(file.exists(file.path(root,"data","Primary62.csv")))
  out <- file.path(root,"reproduced",paste0("S65_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  stopifnot(!dir.exists(out)); dir.create(out, recursive=TRUE)
  inputs <- c("Primary60.csv","Primary62.csv","Extended66.csv","Native_Primary_Reference.csv","ST033_Table3_Sensitivity.csv","RoBMA62_input.csv")
  stopifnot(all(file.copy(file.path(root,"data",inputs),out)), file.copy(file.path(root,"code","00_helpers.R"),out))
  full <- identical(Sys.getenv("FLYWHEEL_RUN_ROBMA"),"1")
  entry <- if(full) "run_full_analysis.R" else "run_frequentist.R"
  run <- function() { old <- getwd(); on.exit(setwd(old)); setwd(out); source(file.path(root,"code",entry),local=new.env(parent=.GlobalEnv),encoding="UTF-8") }
  run()
  a <- read.csv(file.path(out,"S65_OUTPUT","Native_Main_and_Sensitivity.csv")); b <- read.csv(file.path(root,"results","Native_Main_and_Sensitivity.csv"))
  stopifnot(nrow(a)==15L, nrow(b)==15L,!anyDuplicated(a$scenario),setequal(a$scenario,b$scenario))
  b <- b[match(a$scenario,b$scenario),]; keys <- setdiff(names(a),"scenario"); stopifnot(all(keys %in% names(b)))
  tol <- setNames(rep(1e-6,length(keys)),keys); tol[c("effects","study_clusters","Q_E_df")] <- 0; tol["df"] <- 1e-5; tol["generalized_I2"] <- 1e-4
  cmp <- do.call(rbind,lapply(keys,function(k) data.frame(scenario=a$scenario,metric=k,reproduced=a[[k]],reference=b[[k]],difference=abs(a[[k]]-b[[k]]),tolerance=tol[[k]])))
  cmp$status <- ifelse(is.finite(cmp$difference)&cmp$difference<=cmp$tolerance,"PASS","FAIL")
  write.csv(cmp,file.path(out,"Model_Comparison.csv"),row.names=FALSE); stopifnot(all(cmp$status=="PASS"))
  cat("All 15 models agree within stated tolerances. Output:",out,"\n")
})
