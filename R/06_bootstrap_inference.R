source("R/utils.R")
suppressPackageStartupMessages({library(dplyr); library(fixest); library(ggplot2)})
ensure_dirs(); set.seed(8675309)
samples <- readRDS("data/derived/analysis_samples.rds")
ld <- samples$ld; panel <- samples$panel
reps <- as.integer(Sys.getenv("BOOT_REPS", "499")); if (!is.finite(reps) || reps < 99) stop("BOOT_REPS must be at least 99")
ld$state <- as.character(ld$state); panel$state <- as.character(panel$state)
states <- sort(unique(ld$state))

estimate_draw <- function(i) {
  draws <- sample(states, length(states), replace=TRUE)
  ld_b <- bind_rows(lapply(seq_along(draws), function(j) mutate(filter(ld,state==draws[j]), boot_state=j)))
  panel_b <- bind_rows(lapply(seq_along(draws), function(j) mutate(filter(panel,state==draws[j]), boot_state=j,
                                                               boot_fips=interaction(j,fips,drop=TRUE))))
  m_ld <- feols(logcornyield_diff1980_2000~lower+higher+prec_lo+prec_hi|boot_state,ld_b,weights=~corn_area_smooth1980)
  m_panel <- feols(log_yield~lower+higher+prec_lo+prec_hi|boot_fips+year,panel_b,weights=~weight,fixef.rm="none")
  b_ld <- coef(m_ld)["higher"]; b_panel <- coef(m_panel)["higher"]
  data.frame(replicate=i,long_difference=b_ld,panel=b_panel,adaptation_offset=100*(1-b_ld/b_panel))
}
boot <- bind_rows(lapply(seq_len(reps),estimate_draw))
write.csv(boot,"output/tables/state_block_bootstrap.csv",row.names=FALSE)
summary <- bind_rows(lapply(c("long_difference","panel","adaptation_offset"),function(v){
  x<-boot[[v]]; data.frame(statistic=v,replicates=length(x),mean=mean(x),std_error=sd(x),
                          ci_lower=unname(quantile(x,.025)),ci_upper=unname(quantile(x,.975)),
                          probability_below_zero=mean(x<0))
}))
write.csv(summary,"output/tables/bootstrap_summary.csv",row.names=FALSE)
p <- ggplot(boot,aes(adaptation_offset)) + geom_histogram(bins=35,fill="#0F766E",color="white") +
  geom_vline(xintercept=0,linetype="dashed") + labs(title="State-block bootstrap: estimated adaptation offset",
  subtitle=sprintf("%s resamples of states with replacement",format(reps,big.mark=",")),
  x="Percent of panel heat impact offset in long differences",y="Bootstrap draws",
  caption="Negative values imply a more damaging long-difference coefficient; percentile inference.") + theme_audit()
ggsave("output/figures/bootstrap_adaptation_offset.png",p,width=8,height=5,dpi=220)
