dir.create("environment", showWarnings = FALSE, recursive = TRUE)
writeLines(capture.output(sessionInfo()), file.path("environment", "sessionInfo.txt"))
pkgs <- c("metafor", "clubSandwich")
versions <- data.frame(
  package = pkgs,
  version = vapply(pkgs, function(x) as.character(utils::packageVersion(x)), character(1)),
  stringsAsFactors = FALSE
)
utils::write.csv(versions, file.path("environment", "package_versions.csv"), row.names = FALSE)
message("Environment information written to environment/.")
