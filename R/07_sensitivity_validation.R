source("R/utils.R")
suppressPackageStartupMessages({library(haven);library(dplyr);library(fixest);library(ggplot2)})
ensure_dirs(); src<-source_dir(); samples<-readRDS("data/derived/analysis_samples.rds"); ld<-samples$ld; panel<-samples$panel
ld <- ld |> filter(if_all(c(logcornyield_diff1980_2000,lower,higher,prec_lo,prec_hi,corn_area_smooth1980,state),is.finite))
raw<-read_dta(file.path(src,"data","yield_piecewise.dta")) |> filter(longitude>-100,cornsample==1)

# Threshold grid: coefficient, uncertainty, AIC/BIC, and exposure support.
thresholds <- 20:35
th <- bind_rows(lapply(thresholds,function(t){
  z<-raw |> transmute(y=logcornyield_diff1980_2000,state=factor(stfips),weight=corn_area_smooth1980,
    lower=.data[[paste0("dday0_",t,"C_diff1980_2000")]],higher=.data[[paste0("dday",t,"C_diff1980_2000")]],
    prec_lo=prec42_lo,prec_hi=prec42_hi) |> filter(if_all(everything(),~!is.na(.x)))
  m<-feols(y~lower+higher+prec_lo+prec_hi|state,z,weights=~weight,cluster=~state)
  data.frame(threshold=t,estimate=coef(m)["higher"],std_error=se(m)["higher"],AIC=AIC(m),BIC=BIC(m),n=nobs(m),
             positive_exposure=sum(z$higher>0),exposure_share=mean(z$higher>0))
})) |> mutate(delta_AIC=AIC-min(AIC),ci_lower=estimate-1.96*std_error,ci_upper=estimate+1.96*std_error)
write.csv(th,"output/tables/threshold_sensitivity.csv",row.names=FALSE)
p1<-ggplot(th,aes(threshold,estimate))+geom_ribbon(aes(ymin=ci_lower,ymax=ci_upper),fill="#93C5FD",alpha=.45)+
 geom_line(color="#1D4ED8",linewidth=1)+geom_point(color="#1D4ED8")+geom_vline(xintercept=29,linetype="dashed")+
 geom_hline(yintercept=0,color="grey65")+labs(title="Sensitivity to the damaging-heat threshold",subtitle="State-clustered 95% confidence intervals",
 x="Temperature threshold (C)",y="Coefficient on GDD above threshold")+theme_audit()
ggsave("output/figures/threshold_coefficients.png",p1,width=8,height=5,dpi=220)
p2<-ggplot(th,aes(threshold,delta_AIC))+geom_line(color="#0F766E",linewidth=1)+geom_point(aes(size=positive_exposure),color="#0F766E")+
 geom_vline(xintercept=29,linetype="dashed")+labs(title="Threshold fit and empirical support",subtitle="Marker size shows counties with positive above-threshold exposure",
 x="Temperature threshold (C)",y="AIC difference from best threshold",size="Counties exposed")+theme_audit()
ggsave("output/figures/threshold_model_fit.png",p2,width=8,height=5,dpi=220)

# Leave one state out and influential-county exclusions.
states<-sort(unique(ld$state)); loo<-bind_rows(lapply(states,function(s){
 z<-filter(ld,state!=s); m<-feols(logcornyield_diff1980_2000~lower+higher+prec_lo+prec_hi|state,z,weights=~corn_area_smooth1980,cluster=~state)
 data.frame(omitted_state=as.character(s),estimate=coef(m)["higher"],std_error=se(m)["higher"],n=nobs(m))
}))
write.csv(loo,"output/tables/leave_one_state_out.csv",row.names=FALSE)
p3<-ggplot(loo,aes(reorder(omitted_state,estimate),estimate))+geom_hline(yintercept=-.00440072,color="#B91C1C")+
 geom_errorbar(aes(ymin=estimate-1.96*std_error,ymax=estimate+1.96*std_error),width=.15,color="#64748B")+geom_point(color="#0F766E")+
 coord_flip()+labs(title="Leave-one-state-out stability",subtitle="Red line is the full-sample estimate",x="Omitted state FIPS",y="Extreme-heat coefficient")+theme_audit()
ggsave("output/figures/leave_one_state_out.png",p3,width=8,height=8,dpi=220)

diag_fit<-lm(logcornyield_diff1980_2000~lower+higher+prec_lo+prec_hi+state,ld,weights=corn_area_smooth1980)
ld$cook<-cooks.distance(diag_fit); cuts<-c(0,.01,.05,.10)
influence<-bind_rows(lapply(cuts,function(frac){z<-ld |> arrange(cook) |> slice_head(n=floor(nrow(ld)*(1-frac)))
 m<-feols(logcornyield_diff1980_2000~lower+higher+prec_lo+prec_hi|state,z,weights=~corn_area_smooth1980,cluster=~state)
 data.frame(excluded_share=frac,estimate=coef(m)["higher"],std_error=se(m)["higher"],n=nobs(m))}))
write.csv(influence,"output/tables/influence_sensitivity.csv",row.names=FALSE)

# Geographic-block validation: hold out longitude quintiles; benchmark is training weighted mean.
set.seed(823); ld<-ld |> mutate(geo_block=ntile(longitude,5))
geo<-bind_rows(lapply(1:5,function(k){train<-filter(ld,geo_block!=k);test<-filter(ld,geo_block==k)
 climate<-feols(logcornyield_diff1980_2000~lower+higher+prec_lo+prec_hi,train,weights=~corn_area_smooth1980)
 pred<-predict(climate,newdata=test); bench<-weighted.mean(train$logcornyield_diff1980_2000,train$corn_area_smooth1980)
 bind_rows(data.frame(block=k,model="Climate model",n=nrow(test),RMSE=sqrt(weighted.mean((test$logcornyield_diff1980_2000-pred)^2,test$corn_area_smooth1980))),
           data.frame(block=k,model="Weighted-mean benchmark",n=nrow(test),RMSE=sqrt(weighted.mean((test$logcornyield_diff1980_2000-bench)^2,test$corn_area_smooth1980))))}))
write.csv(geo,"output/tables/geographic_block_validation.csv",row.names=FALSE)

# Temporal validation on annual panel: train through 1997 and predict 1998-2002 with county FE and linear trend.
panel_valid <- panel |> filter(is.finite(log_yield),is.finite(lower),is.finite(higher),is.finite(prec_lo),is.finite(prec_hi),is.finite(weight),weight>0)
train<-filter(panel_valid,year<=1997); test<-filter(panel_valid,year>=1998)
tm<-feols(log_yield~lower+higher+prec_lo+prec_hi+year|fips,train,weights=~weight,fixef.rm="none")
pred<-predict(tm,newdata=test); county_mean<-train |> group_by(fips) |> summarise(benchmark=weighted.mean(log_yield,weight,na.rm=TRUE),.groups="drop")
test<-left_join(test,county_mean,by="fips")
valid_pred <- is.finite(pred) & is.finite(test$log_yield) & is.finite(test$weight)
valid_bench <- is.finite(test$benchmark) & is.finite(test$log_yield) & is.finite(test$weight)
temporal<-data.frame(model=c("Climate + county FE + trend","County historical mean"),
 n=c(sum(valid_pred),sum(valid_bench)),
 RMSE=c(sqrt(weighted.mean((test$log_yield[valid_pred]-pred[valid_pred])^2,test$weight[valid_pred])),sqrt(weighted.mean((test$log_yield[valid_bench]-test$benchmark[valid_bench])^2,test$weight[valid_bench]))))
write.csv(temporal,"output/tables/temporal_validation.csv",row.names=FALSE)
