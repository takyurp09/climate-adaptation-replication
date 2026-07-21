source("R/utils.R")
ensure_dirs()
url <- "https://www.openicpsr.org/openicpsr/project/114567/version/V1/view"
stop(paste(
  "Automated download is intentionally not guessed because openICPSR uses a versioned delivery endpoint.",
  "Download the official package from", url,
  "and extract it to data/raw/replication, or set BURKE_EMERICK_SOURCE.", sep = "\n"
))

