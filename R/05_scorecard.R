source("R/utils.R")
ensure_dirs(); targets <- read.csv("config/targets.csv", check.names=FALSE)
actual <- read.csv("output/tables/core_estimates.csv")
actual$term_label <- ifelse(actual$term == "higher", "GDD above threshold", actual$term)
key <- merge(targets[targets$exhibit == "Table 1",], actual,
             by.x=c("model","term"), by.y=c("model","term_label"), all.x=TRUE)
key$absolute_difference <- abs(key$estimate - key$published_estimate)
key$status <- ifelse(is.na(key$estimate), "Unresolved",
                     ifelse(key$absolute_difference <= key$tolerance & key$n == key$published_n, "Matched",
                            ifelse(key$absolute_difference <= 5*key$tolerance, "Approximately matched", "Unresolved")))
write.csv(key, "output/audit/reproduction_scorecard.csv", row.names=FALSE)
lines <- c("# Reproduction scorecard", "", "| Exhibit | Model | Published | Reproduced | N | Status |",
  "|---|---|---:|---:|---:|---|",
  sprintf("| %s | %s | %.4f | %s | %s | %s |", key$exhibit, key$model, key$published_estimate,
          ifelse(is.na(key$estimate), "NA", sprintf("%.4f",key$estimate)),
          ifelse(is.na(key$n), "NA", key$n), key$status))
writeLines(lines, "output/audit/SCORECARD.md")

