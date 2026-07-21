source("R/utils.R")
suppressPackageStartupMessages({library(haven); library(dplyr); library(fixest)})
ensure_dirs(); src <- source_dir()

ld <- read_dta(file.path(src, "data", "yield_piecewise.dta")) |>
  mutate(lower = dday0_29C_diff1980_2000, higher = dday29C_diff1980_2000,
         prec_lo = prec42_lo, prec_hi = prec42_hi, state = factor(stfips))
ld_sample <- ld |> filter(longitude > -100, cornsample == 1)
ld_fit <- feols(logcornyield_diff1980_2000 ~ lower + higher + prec_lo + prec_hi | state,
                data = ld_sample, weights = ~corn_area_smooth1980, cluster = ~state)

panel <- read_dta(file.path(src, "data", "us_panel.dta")) |>
  mutate(state = factor(state_fips(fips)), log_yield = log(cornyield),
         lower = dday0C - dday29C, higher = dday29C,
         prec_lo = (prec - 42) * (prec <= 42), prec_hi = (prec - 42) * (prec > 42)) |>
  group_by(fips) |> mutate(weight = mean(corn_area[year >= 1978 & year <= 2002], na.rm = TRUE)) |> ungroup() |>
  filter(longitude > -100, year >= 1978, year <= 2002)
panel_fit <- feols(log_yield ~ lower + higher + prec_lo + prec_hi | fips + year,
                   data = panel, weights = ~weight, cluster = ~state, fixef.rm = "none")
panel_state_year <- feols(log_yield ~ lower + higher + prec_lo + prec_hi | fips + state^year,
                          data = panel, weights = ~weight, cluster = ~state, fixef.rm = "none")

models <- rbind(tidy_fixest(ld_fit, "Long difference + state FE"),
                tidy_fixest(panel_fit, "Panel + county/year FE"),
                tidy_fixest(panel_state_year, "Panel + county/state-year FE"))
write.csv(models, "output/tables/core_estimates.csv", row.names = FALSE)
saveRDS(list(ld = ld_fit, panel = panel_fit, panel_state_year = panel_state_year), "data/derived/core_models.rds")
saveRDS(list(ld = ld_sample, panel = panel), "data/derived/analysis_samples.rds")
