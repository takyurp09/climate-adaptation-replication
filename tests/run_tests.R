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
message("All repository checks passed.")

