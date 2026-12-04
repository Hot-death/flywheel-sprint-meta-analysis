# Run from repository root. Rebuild six figures with fresh outputs.
local({
  root <- normalizePath(getwd(),winslash="/",mustWork=TRUE)
  stopifnot(file.exists(file.path(root,"data","Primary62.csv")))
  out <- file.path(root,"reproduced",paste0("Figures_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  stopifnot(!dir.exists(out)); qroot <- file.path(out,"figure_inputs"); dir.create(file.path(qroot,"inputs"),recursive=TRUE)
  src <- list.files(file.path(root,"data"),pattern="[.]csv$",full.names=TRUE)
  stopifnot(all(file.copy(src,file.path(qroot,"inputs"))), file.copy(file.path(root,"code","00_helpers.R"),qroot))
  draw <- function(){old <- Sys.getenv("FLYWHEEL_QC_ROOT",unset=NA_character_); on.exit(if(is.na(old))Sys.unsetenv("FLYWHEEL_QC_ROOT") else Sys.setenv(FLYWHEEL_QC_ROOT=old)); Sys.setenv(FLYWHEEL_QC_ROOT=qroot); source(file.path(root,"code","draw_figures.R"),encoding="UTF-8")}
  draw()
  source(file.path(root,"code","funnel.R"),encoding="UTF-8")
  cat("V4 output:",out,"\n")
})
