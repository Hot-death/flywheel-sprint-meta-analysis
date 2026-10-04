dir.create(file.path("reproduced", "environment"), showWarnings = FALSE, recursive = TRUE)
writeLines(capture.output(sessionInfo()), file.path("reproduced", "environment", "session.txt"))
pkgs <- c("metafor", "clubSandwich", "RoBMA")
pkgs <- pkgs[vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
versions <- data.frame(
  package = pkgs,
  version = vapply(pkgs, function(x) as.character(utils::packageVersion(x)), character(1)),
  stringsAsFactors = FALSE
)
utils::write.csv(versions, file.path("reproduced", "environment", "packages.csv"), row.names = FALSE)
message("Environment information written to reproduced/environment/.")
