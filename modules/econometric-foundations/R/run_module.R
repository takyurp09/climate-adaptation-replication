source("R/utils.R")
suppressPackageStartupMessages({library(haven); library(dplyr); library(fixest); library(ggplot2)})

module <- "modules/econometric-foundations"
fig_dir <- file.path(module, "output/figures")
tab_dir <- file.path(module, "output/tables")
dir.create(fig_dir, recursive=TRUE, showWarnings=FALSE)
dir.create(tab_dir, recursive=TRUE, showWarnings=FALSE)

src <- source_dir()
d <- read_dta(file.path(src, "data", "yield_piecewise.dta")) |>
  mutate(state=factor(stfips), lower=dday0_29C_diff1980_2000,
         higher=dday29C_diff1980_2000, prec_lo=prec42_lo, prec_hi=prec42_hi,
         y=logcornyield_diff1980_2000, weight=corn_area_smooth1980,
         temp_change=tavg_smooth2000-tavg_smooth1980) |>
  filter(longitude > -100, cornsample == 1) |>
  filter(if_all(c(y,lower,higher,prec_lo,prec_hi,weight,state), is.finite))

# 1. Frisch-Waugh-Lovell theorem: partial out controls and state fixed effects.
full <- feols(y ~ lower + higher + prec_lo + prec_hi | state, d,
              weights=~weight, cluster=~state)
y_aux <- feols(y ~ lower + prec_lo + prec_hi | state, d, weights=~weight)
x_aux <- feols(higher ~ lower + prec_lo + prec_hi | state, d, weights=~weight)
fwl <- lm(resid(y_aux) ~ 0 + resid(x_aux), weights=d$weight)
fwl_table <- data.frame(
  estimator=c("Full weighted regression", "FWL residual regression"),
  coefficient=c(coef(full)["higher"], unname(coef(fwl)[1])),
  absolute_difference=c(0, abs(coef(full)["higher"]-coef(fwl)[1])),
  observations=nrow(d))
write.csv(fwl_table, file.path(tab_dir,"fwl_verification.csv"), row.names=FALSE)

p_fwl <- ggplot(data.frame(x=resid(x_aux), y=resid(y_aux), w=sqrt(d$weight)), aes(x,y)) +
  geom_point(aes(size=w), alpha=.22, color="#334155") +
  geom_abline(slope=coef(fwl)[1], intercept=0, color="#B91C1C", linewidth=1) +
  scale_size(range=c(.2,2.4), guide="none") +
  labs(title="Frisch-Waugh-Lovell decomposition",
       subtitle=sprintf("Residual slope = %.7f; full-model coefficient = %.7f",coef(fwl)[1],coef(full)["higher"]),
       x="Extreme-heat exposure, residualized", y="Log-yield change, residualized",
       caption="Controls and state fixed effects are partialled out; marker size reflects regression weight.") + theme_audit()
ggsave(file.path(fig_dir,"fwl_decomposition.png"),p_fwl,width=8,height=5.2,dpi=220)

# 2. Wald tests written explicitly so the restriction matrix is transparent.
wald_test <- function(model, label, R) {
  b <- coef(model); v <- vcov(model); delta <- drop(R %*% b)
  stat <- drop(t(delta) %*% solve(R %*% v %*% t(R)) %*% delta)
  data.frame(hypothesis=label, restrictions=nrow(R), chi_square=stat,
             p_value=pchisq(stat,nrow(R),lower.tail=FALSE))
}
terms <- names(coef(full))
R_equal <- matrix(0,1,length(terms),dimnames=list(NULL,terms)); R_equal[1,c("lower","higher")] <- c(1,-1)
R_prec <- matrix(0,2,length(terms),dimnames=list(NULL,terms)); R_prec[1,"prec_lo"]<-1; R_prec[2,"prec_hi"]<-1
tests <- rbind(wald_test(full,"Equal temperature slopes below and above 29C",R_equal),
               wald_test(full,"Precipitation terms jointly equal zero",R_prec))
write.csv(tests,file.path(tab_dir,"hypothesis_tests.csv"),row.names=FALSE)

# 3. Compare linear, quadratic, and piecewise temperature functions on one sample.
models <- list(
  "Linear mean temperature"=feols(y~temp_change+prec_lo+prec_hi|state,d,weights=~weight),
  "Quadratic mean temperature"=feols(y~temp_change+I(temp_change^2)+prec_lo+prec_hi|state,d,weights=~weight),
  "Piecewise GDD: 29C"=full
)
for (threshold in c(26,28,30,32)) {
  lo <- paste0("dday0_",threshold,"C_diff1980_2000"); hi <- paste0("dday",threshold,"C_diff1980_2000")
  dd <- d; dd$lo_t <- dd[[lo]]; dd$hi_t <- dd[[hi]]
  models[[paste0("Piecewise GDD: ",threshold,"C")]] <- feols(y~lo_t+hi_t+prec_lo+prec_hi|state,dd,weights=~weight)
}
model_fit <- do.call(rbind,lapply(names(models),function(nm) data.frame(
  model=nm,n=stats::nobs(models[[nm]]),parameters=length(coef(models[[nm]])),
  AIC=AIC(models[[nm]]),BIC=BIC(models[[nm]]),RMSE=sqrt(mean(resid(models[[nm]])^2)))))
model_fit$delta_AIC <- model_fit$AIC-min(model_fit$AIC)
write.csv(model_fit,file.path(tab_dir,"functional_form_comparison.csv"),row.names=FALSE)

p_fit <- ggplot(model_fit,aes(delta_AIC,reorder(model,delta_AIC))) +
  geom_col(fill="#0F766E",width=.65) + labs(title="Functional-form comparison",
  subtitle="Lower AIC indicates better in-sample fit after penalizing complexity",x="AIC difference from best model",y=NULL) + theme_audit()
ggsave(file.path(fig_dir,"functional_form_comparison.png"),p_fit,width=8,height=5,dpi=220)

# 4. Regression diagnostics using the algebraically equivalent dummy-variable WLS model.
diag_fit <- lm(y~lower+higher+prec_lo+prec_hi+state,d,weights=weight)
diagnostics <- d |> transmute(fips,state,fitted=fitted(diag_fit),residual=resid(diag_fit),
                              standardized=rstandard(diag_fit),leverage=hatvalues(diag_fit),cooks_distance=cooks.distance(diag_fit))
write.csv(diagnostics |> arrange(desc(cooks_distance)) |> head(20),file.path(tab_dir,"influential_counties.csv"),row.names=FALSE)
p_diag <- ggplot(diagnostics,aes(fitted,standardized)) + geom_hline(yintercept=c(-2,0,2),linetype=c("dashed","solid","dashed"),color="grey65") +
  geom_point(aes(size=leverage,color=cooks_distance),alpha=.55) + scale_color_viridis_c(option="C",trans="sqrt") +
  scale_size(range=c(.5,3)) + labs(title="Residual and influence diagnostic",x="Fitted change in log corn yield",
  y="Standardized residual",color="Cook's distance",size="Leverage") + theme_audit()
ggsave(file.path(fig_dir,"residual_influence.png"),p_diag,width=8,height=5.3,dpi=220)

# 5. Parameter stability across historical periods and baseline climates.
d$hot_baseline <- factor(ifelse(d$tavg_smooth1980>=median(d$tavg_smooth1980,na.rm=TRUE),"Warmer baseline","Cooler baseline"))
hetero <- feols(y~lower+higher*hot_baseline+prec_lo+prec_hi|state,d,weights=~weight,cluster=~state)
period_data <- bind_rows(
  d |> transmute(fips,state,period="1960-1980",y=logcornyield_diff1960_1980,
    lower=dday0_29C_diff1960_1980,higher=dday29C_diff1960_1980,prec_lo,prec_hi,weight=corn_area_smooth1980),
  d |> transmute(fips,state,period="1980-2000",y,lower,higher,prec_lo,prec_hi,weight)) |> filter(if_all(c(y,lower,higher,weight),is.finite))
period_models <- lapply(split(period_data,period_data$period),function(z) feols(y~lower+higher+prec_lo+prec_hi|state,z,weights=~weight,cluster=~state))
stability <- rbind(tidy_fixest(period_models[["1960-1980"]],"1960-1980"),tidy_fixest(period_models[["1980-2000"]],"1980-2000")) |> filter(term=="higher")
write.csv(stability,file.path(tab_dir,"parameter_stability.csv"),row.names=FALSE)

p_stab <- ggplot(stability,aes(estimate,model)) + geom_vline(xintercept=0,color="grey65") +
  geom_errorbar(aes(xmin=estimate-1.96*std_error,xmax=estimate+1.96*std_error),orientation="y",width=.12) +
  geom_point(size=3,color="#B91C1C") + labs(title="Extreme-heat coefficient across historical periods",
  subtitle="State-clustered 95% confidence intervals",x="Coefficient on GDD above 29C",y=NULL) + theme_audit()
ggsave(file.path(fig_dir,"parameter_stability.png"),p_stab,width=8,height=4.2,dpi=220)

# 6. Five-fold held-out prediction, stratified within state so fixed effects are estimable.
set.seed(822)
d <- d |> group_by(state) |> mutate(fold=sample(rep(1:5,length.out=n()))) |> ungroup()
pred_specs <- c("Linear"="y~temp_change+prec_lo+prec_hi|state",
                "Quadratic"="y~temp_change+I(temp_change^2)+prec_lo+prec_hi|state",
                "Piecewise GDD"="y~lower+higher+prec_lo+prec_hi|state")
cv <- do.call(rbind,lapply(names(pred_specs),function(nm) do.call(rbind,lapply(1:5,function(k){
  train<-filter(d,fold!=k); test<-filter(d,fold==k)
  fit<-feols(as.formula(pred_specs[[nm]]),train,weights=~weight)
  pred<-predict(fit,newdata=test)
  data.frame(model=nm,fold=k,n=sum(is.finite(pred)),RMSE=sqrt(weighted.mean((test$y-pred)^2,test$weight,na.rm=TRUE)),
             MAE=weighted.mean(abs(test$y-pred),test$weight,na.rm=TRUE))
}))))
write.csv(cv,file.path(tab_dir,"cross_validation.csv"),row.names=FALSE)
cv_summary <- cv |> group_by(model) |> summarise(RMSE_sd=sd(RMSE),RMSE=mean(RMSE),MAE=mean(MAE),.groups="drop")
write.csv(cv_summary,file.path(tab_dir,"cross_validation_summary.csv"),row.names=FALSE)
p_cv <- ggplot(cv_summary,aes(RMSE,reorder(model,RMSE))) + geom_col(fill="#2563EB",width=.62) +
  geom_errorbar(aes(xmin=RMSE-RMSE_sd,xmax=RMSE+RMSE_sd),orientation="y",width=.12) +
  labs(title="Held-out prediction across functional forms",subtitle="Five folds stratified within state; bars show mean RMSE +/- one fold SD",
       x="Corn-area-weighted RMSE",y=NULL) + theme_audit()
ggsave(file.path(fig_dir,"cross_validation.png"),p_cv,width=8,height=4.5,dpi=220)

stopifnot(abs(fwl_table$coefficient[1]-fwl_table$coefficient[2])<1e-10)
message("ECON 822 econometric foundations module completed.")
