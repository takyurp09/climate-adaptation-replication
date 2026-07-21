source("R/utils.R")
suppressPackageStartupMessages({library(fixest); library(ggplot2)})
ensure_dirs(); models <- readRDS("data/derived/core_models.rds")

curve_for <- function(model, label) {
  grid <- data.frame(temp = seq(0, 40, by = .25))
  grid$x_low <- pmin(grid$temp, 29)
  grid$x_high <- pmax(grid$temp - 29, 0)
  b <- coef(model)[c("lower", "higher")]
  v <- vcov(model)[c("lower", "higher"), c("lower", "higher")]
  x <- as.matrix(grid[c("x_low", "x_high")])
  grid$estimate <- drop(x %*% b)
  grid$std_error <- sqrt(rowSums((x %*% v) * x))
  grid$estimate <- grid$estimate - grid$estimate[grid$temp == 0]
  grid$lower <- grid$estimate - 1.96 * grid$std_error
  grid$upper <- grid$estimate + 1.96 * grid$std_error
  grid$model <- label
  grid
}
curves <- rbind(curve_for(models$ld, "Long difference"), curve_for(models$panel, "Annual panel"))
write.csv(curves, "output/tables/temperature_response.csv", row.names = FALSE)
p <- ggplot(curves, aes(temp, estimate, color=model, fill=model)) +
  geom_ribbon(aes(ymin=lower, ymax=upper), alpha=.13, color=NA) + geom_line(linewidth=1) +
  geom_vline(xintercept=29, linetype="dashed", color="grey45") + geom_hline(yintercept=0, color="grey70") +
  annotate("text", x=29.4, y=max(curves$upper,na.rm=TRUE)*.82, label="29C threshold", hjust=0, size=3.5) +
  scale_color_manual(values=c("Annual panel"="#2563EB","Long difference"="#B91C1C")) +
  scale_fill_manual(values=c("Annual panel"="#2563EB","Long difference"="#B91C1C")) +
  labs(title="Temperature-response functions: panel versus long differences",
       subtitle="Normalized predicted log yield with 95% confidence bands",
       x="Growing degree-day temperature bin (C)", y="Normalized predicted log yield", color=NULL, fill=NULL,
       caption="Bands use the model variance-covariance matrix; state-clustered inference.") + theme_audit()
ggsave("output/figures/temperature_response.png", p, width=9, height=5.7, dpi=220)

