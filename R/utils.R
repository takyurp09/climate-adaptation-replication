project_root <- function() normalizePath(".", mustWork = TRUE)

source_dir <- function() {
  supplied <- Sys.getenv("BURKE_EMERICK_SOURCE", unset = "")
  candidates <- c(supplied, file.path("data", "raw", "replication"))
  candidates <- candidates[nzchar(candidates)]
  hit <- candidates[file.exists(file.path(candidates, "data", "us_panel.dta"))]
  if (!length(hit)) stop("Source package not found. Run R/00_acquire_data.R or set BURKE_EMERICK_SOURCE.")
  normalizePath(hit[[1]])
}

ensure_dirs <- function() {
  dirs <- c("data/derived", "output/audit", "output/figures", "output/tables")
  invisible(lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE))
}

state_fips <- function(fips) as.integer(substr(sprintf("%05d", as.integer(fips)), 1, 2))

theme_audit <- function() {
  ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(plot.title.position = "plot", panel.grid.minor = ggplot2::element_blank(),
                   legend.position = "bottom")
}

tidy_fixest <- function(model, model_name) {
  ct <- as.data.frame(fixest::coeftable(model))
  data.frame(model = model_name, term = rownames(ct), estimate = ct[[1]], std_error = ct[[2]],
             statistic = ct[[3]], p_value = ct[[4]], n = stats::nobs(model), row.names = NULL)
}

