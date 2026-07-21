source("R/utils.R")
dir.create("data/raw",recursive=TRUE,showWarnings=FALSE)
required <- c("data/us_panel.dta","data/yield_piecewise.dta","data/farmCensusData.dta",
              "code/MakeTable1.do","code/MakeTable5.do","output/Table1.tex","output/Figure6.pdf")
validate <- function(path) {
  missing <- required[!file.exists(file.path(path,required))]
  if(length(missing)) stop("Source package is incomplete; missing: ",paste(missing,collapse=", "))
  message("Validated official source structure at ",normalizePath(path)); invisible(path)
}
supplied<-Sys.getenv("BURKE_EMERICK_SOURCE","")
if(nzchar(supplied)){validate(supplied);quit(save="no",status=0)}
dest<-file.path("data","raw","replication")
if(dir.exists(dest)){validate(dest);quit(save="no",status=0)}
zipfile<-file.path("data","raw","burke_emerick_replication.zip")
expected_sha256<-"08db66c5009df7347c5ef225a2d07b79b9e00bc723a90bccb4264d0ff7e7bcff"
if(!file.exists(zipfile)){
  endpoint<-"https://www.openicpsr.org/openicpsr/project/114567/version/V1/download"
  message("Downloading official openICPSR version V1...")
  ok<-tryCatch({download.file(endpoint,zipfile,mode="wb",quiet=FALSE);TRUE},error=function(e)FALSE)
  if(!ok || !file.exists(zipfile) || file.info(zipfile)$size<1e6){
    if(file.exists(zipfile)) unlink(zipfile)
    stop(paste("The official archive blocked automated delivery (often a Cloudflare browser challenge).",
      "Download V1 from https://doi.org/10.3886/E114567V1 and save it as",zipfile,
      "then rerun this script. The remaining validation and extraction are automatic."))
  }
}
sha<-tolower(system2("openssl",c("dgst","-sha256",shQuote(zipfile)),stdout=TRUE))
sha<-sub(".*= ","",sha)
if(!identical(sha,expected_sha256)) stop("Archive SHA-256 mismatch. Expected ",expected_sha256,"; received ",sha)
tmp<-tempfile("burke-emerick-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE),add=TRUE)
unzip(zipfile,exdir=tmp)
candidate<-if(dir.exists(file.path(tmp,"replication"))) file.path(tmp,"replication") else tmp
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
file.copy(list.files(candidate,full.names=TRUE,all.files=TRUE,no..=TRUE),dest,recursive=TRUE)
validate(dest)

