targets <- read.csv("config/targets.csv")
stopifnot(all(targets$tolerance > 0), !anyDuplicated(targets[c("exhibit","model","term")]))
if (file.exists("output/tables/core_estimates.csv")) {
  x <- read.csv("output/tables/core_estimates.csv")
  stopifnot(all(is.finite(x$estimate)), all(x$std_error > 0), all(x$n > 1000))
}
if (file.exists("output/audit/reproduction_scorecard.csv")) {
  s <- read.csv("output/audit/reproduction_scorecard.csv")
  stopifnot(all(s$status %in% c("Matched","Approximately matched","Unresolved")))
}
fwl_path <- "modules/econometric-foundations/output/tables/fwl_verification.csv"
if (file.exists(fwl_path)) {
  fwl <- read.csv(fwl_path)
  stopifnot(nrow(fwl)==2, max(fwl$absolute_difference)<1e-10)
}
cv_path <- "modules/econometric-foundations/output/tables/cross_validation_summary.csv"
if (file.exists(cv_path)) {
  cv <- read.csv(cv_path)
  stopifnot(nrow(cv)==3, all(is.finite(cv$RMSE)), all(is.finite(cv$RMSE_sd)), all(cv$RMSE>0))
}
for (path in c("output/tables/temporal_validation.csv","output/tables/bootstrap_summary.csv","output/tables/threshold_sensitivity.csv")) {
  if (file.exists(path)) {
    x <- read.csv(path)
    numeric <- vapply(x,is.numeric,logical(1))
    stopifnot(all(vapply(x[numeric],function(z) all(is.finite(z)),logical(1))))
  }
}
full_scorecard <- "output/audit/full_exhibit_scorecard.csv"
if (file.exists(full_scorecard)) stopifnot(nrow(read.csv(full_scorecard))==11)
message("All repository checks passed.")
