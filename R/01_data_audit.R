source("R/utils.R")
suppressPackageStartupMessages(library(haven))
ensure_dirs(); src <- source_dir()
files <- list.files(file.path(src, "data"), full.names = TRUE)
rows <- lapply(files, function(f) {
  info <- file.info(f)
  if (grepl("\\.dta$", f)) {
    d <- read_dta(f, n_max = 0)
    n <- nrow(read_dta(f, col_select = 1))
    vars <- ncol(d)
  } else {
    n <- length(readLines(f, warn = FALSE)) - 1; vars <- NA_integer_
  }
  data.frame(file = basename(f), bytes = info$size, observations = n, variables = vars,
             md5 = unname(tools::md5sum(f)))
})
manifest <- do.call(rbind, rows)
write.csv(manifest, "output/audit/source_manifest.csv", row.names = FALSE)
writeLines(c("# Data audit", "", sprintf("Validated %d source datasets.", nrow(manifest)), "",
             "The manifest records dimensions, byte size, and MD5 checksums without redistributing source files."),
           "output/audit/data_audit.md")

