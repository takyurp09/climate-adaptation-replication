source("R/utils.R")
suppressPackageStartupMessages({library(fixest); library(dplyr); library(ggplot2)})
ensure_dirs(); s <- readRDS("data/derived/analysis_samples.rds"); d <- s$ld
specs <- list(
  "Baseline: state clustered" = feols(logcornyield_diff1980_2000 ~ lower+higher+prec_lo+prec_hi | state, d, weights=~corn_area_smooth1980, cluster=~state),
  "HC1 inference" = feols(logcornyield_diff1980_2000 ~ lower+higher+prec_lo+prec_hi | state, d, weights=~corn_area_smooth1980, vcov="hetero"),
  "Unweighted" = feols(logcornyield_diff1980_2000 ~ lower+higher+prec_lo+prec_hi | state, d, cluster=~state),
  "Trim temperature-change tails" = feols(logcornyield_diff1980_2000 ~ lower+higher+prec_lo+prec_hi | state,
    filter(d, between(higher, quantile(higher,.01,na.rm=TRUE), quantile(higher,.99,na.rm=TRUE))), weights=~corn_area_smooth1980, cluster=~state)
)
rob <- do.call(rbind, Map(tidy_fixest, specs, names(specs))) |> filter(term == "higher")
write.csv(rob, "output/tables/robustness_estimates.csv", row.names=FALSE)
p <- ggplot(rob, aes(estimate, reorder(model, estimate))) + geom_vline(xintercept=0, color="grey65") +
  geom_errorbarh(aes(xmin=estimate-1.96*std_error, xmax=estimate+1.96*std_error), height=.15, color="#475569") +
  geom_point(size=3, color="#B91C1C") + labs(title="Extreme-heat coefficient across specifications",
    subtitle="Point estimates with 95% confidence intervals", x="Coefficient on GDD above 29C", y=NULL) + theme_audit()
ggsave("output/figures/robustness_forest.png", p, width=8, height=4.8, dpi=220)

