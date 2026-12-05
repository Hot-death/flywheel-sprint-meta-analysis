# Reproduce the current start-offset models from the repository root.
local({
  root <- normalizePath(getwd(), winslash="/", mustWork=TRUE)
  src <- file.path(root,"code","start_offset")
  stopifnot(file.exists(file.path(src,"Run_Strict_Offset_QC.R")))
  out <- file.path(root,"reproduced",paste0("Start_offset_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  stopifnot(dir.create(out,recursive=TRUE))
  stopifnot(all(file.copy(list.files(src,full.names=TRUE),out)))
  old <- getwd(); on.exit(setwd(old)); setwd(out)
  source("Run_Strict_Offset_QC.R",local=new.env(parent=.GlobalEnv),encoding="UTF-8")
})
