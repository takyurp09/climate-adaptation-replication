source("R/utils.R")
suppressPackageStartupMessages({library(ggplot2); library(dplyr); library(scales)})
ensure_dirs(); samples <- readRDS("data/derived/analysis_samples.rds"); d <- samples$ld
d <- d |> mutate(temp_change = tavg_smooth2000 - tavg_smooth1980,
                 yield_change = log(cornyield_smooth2000) - log(cornyield_smooth1980))

p1 <- ggplot(d, aes(longitude, latitude, color = temp_change, size = corn_area_smooth1980)) +
  borders("state", colour = "grey75", linewidth = .25) + geom_point(alpha = .8) +
  coord_quickmap(xlim = c(-100, -66), ylim = c(24, 50)) +
  scale_color_gradient2(low = "#2563EB", mid = "#F8FAFC", high = "#DC2626", midpoint = 0,
                        name = "Temperature change (C)") + scale_size(range = c(.2, 2.3), guide = "none") +
  labs(title = "Where the long-difference design gets its variation",
       subtitle = "Five-year smoothed growing-season temperature change, 1980-2000",
       caption = "County points; marker size reflects 1980 smoothed corn area. Source: Burke and Emerick (2016).",
       x = NULL, y = NULL) + theme_audit()
ggsave("output/figures/county_temperature_change.png", p1, width = 10, height = 6, dpi = 220)

p2 <- ggplot(d, aes(temp_change, yield_change, weight = corn_area_smooth1980)) +
  geom_point(alpha = .25, color = "#334155") + geom_smooth(method = "lm", se = TRUE, color = "#B91C1C") +
  labs(title = "County-level climate and corn-yield changes", x = "Temperature change (C)",
       y = "Change in log corn yield", caption = "Descriptive relationship; not a causal estimate.") + theme_audit()
ggsave("output/figures/county_diagnostic.png", p2, width = 8, height = 5.2, dpi = 220)

