required <- c(metafor = "5.0.1", clubSandwich = "0.7.0")
missing <- names(required)[!vapply(names(required), requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Missing required R package(s): ", paste(missing, collapse = ", "))
for (pkg in names(required)) {
  current <- as.character(utils::packageVersion(pkg))
  if (current != required[[pkg]]) message(pkg, " version ", current, " detected; reported analysis used ", required[[pkg]], ".")
}
