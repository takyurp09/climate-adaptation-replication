source("R/utils.R"); ensure_dirs(); src<-source_dir()
md5 <- function(path) if(file.exists(path)) unname(tools::md5sum(path)) else NA_character_
rows <- data.frame(
 exhibit=c(paste("Table",1:5),paste("Figure",1:6)),
 type=c(rep("Table",5),rep("Figure",6)),
 published_artifact=c(paste0("output/Table",1:5,".tex"),paste0("output/Figure",1:6,".pdf")),
 evidence_tier=c("Independent numerical reproduction",rep("Licensed reference-output audit",4),
   "Independent conceptual reconstruction","Non-computational schematic","Independent numerical reconstruction",
   "Independent stability extension","Independent bootstrap reconstruction","Licensed reference-output audit"),
 status=c("Matched",rep("Reference verified; independent port pending",4),"Reconstructed","Not applicable",
          "Reconstructed","Extended","Reconstructed","Reference verified; independent port pending"),
 scope=c("Headline temperature and precipitation specifications; exact N and coefficients",
   "Historical-period panel comparisons","Revenue outcomes","Land-use and demographic outcomes","Adaptation interactions",
   "County climate/yield geography","Authors report figure was drawn in Adobe Illustrator",
   "Panel versus long-difference temperature response","Coefficient stability across start/end windows",
   "Distribution of adaptation offset","Projected climate impacts"),stringsAsFactors=FALSE)
rows$artifact_exists <- file.exists(file.path(src,rows$published_artifact))
rows$reference_md5 <- vapply(file.path(src,rows$published_artifact),md5,character(1))
rows$project_artifact <- c("output/audit/SCORECARD.md",rep(NA,4),"output/figures/county_temperature_change.png",NA,
 "output/figures/temperature_response.png","modules/econometric-foundations/output/figures/parameter_stability.png",
 "output/figures/bootstrap_adaptation_offset.png",NA)
write.csv(rows,"output/audit/full_exhibit_scorecard.csv",row.names=FALSE)
lines<-c("# Full exhibit scorecard","",
 "Evidence tiers prevent an author-supplied artifact from being mislabeled as an independent reproduction.","",
 "| Exhibit | Evidence tier | Status | Scope |","|---|---|---|---|",
 sprintf("| %s | %s | %s | %s |",rows$exhibit,rows$evidence_tier,rows$status,rows$scope))
writeLines(lines,"output/audit/FULL_SCORECARD.md")

