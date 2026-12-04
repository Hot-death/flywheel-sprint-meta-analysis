# Descriptive funnel plot from the frozen 62 effects; run from repository root.
local({
  root <- normalizePath(getwd(),winslash="/",mustWork=TRUE)
  out <- file.path(root,"reproduced",paste0("Funnel_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  stopifnot(!dir.exists(out)); dir.create(out,recursive=TRUE)
  readin <- function(n) read.csv(file.path(root,"data",n),fileEncoding="UTF-8-BOM",stringsAsFactors=FALSE)
  d <- readin("Primary62.csv"); m <- readin("Native_Main_and_Sensitivity.csv"); m <- m[m$scenario=="Mechanical62",]
  stopifnot(nrow(d)==62L,length(unique(d$study_id))==33L,!anyDuplicated(d$effect_id),nrow(m)==1L,m$effects==62L,m$study_clusters==33L,abs(m$estimate-.276182)<1e-6,all(is.finite(d$hedges_g)),all(is.finite(d$sampling_variance_r0_70)),all(d$sampling_variance_r0_70>0))
  g <- d$hedges_g; se <- sqrt(d$sampling_variance_r0_70); mu <- m$estimate
  active <- d$comparator_class=="active_non_FRT"; passive <- d$comparator_class=="passive_or_usual"; stopifnot(sum(active)==35L,sum(passive)==27L,all(active|passive))
  ref <- readin("Funnel_Plot_Data.csv"); ix <- match(d$effect_id,ref$effect_id); stopifnot(nrow(ref)==62L,!anyNA(ix),!anyDuplicated(ix),all(d$study_id==ref$study_id[ix]),all(d$comparator_class==ref$comparator[ix]),max(abs(g-ref$hedges_g[ix]))<1e-12,max(abs(se-ref$standard_error[ix]))<1e-12)
  smax <- max(se)*1.12; xlim <- range(g,mu-1.96*smax,mu+1.96*smax)+c(-.15,.15)
  family <- if(.Platform$OS.type=="windows") "Arial" else "sans"
  draw <- function(){
    par(mar=c(4.8,5,1,1),family=family,las=1,cex.axis=.95,cex.lab=1)
    plot(g,se,type="n",xlim=xlim,ylim=c(smax,0),xlab="Hedges' g",ylab="Standard error",bty="l",xaxs="i",yaxs="i")
    abline(v=mu,lwd=1.4); lines(mu-1.96*c(0,smax),c(0,smax),lty=2,col="grey45"); lines(mu+1.96*c(0,smax),c(0,smax),lty=2,col="grey45")
    points(g[active],se[active],pch=15,cex=.85); points(g[passive],se[passive],pch=0,cex=.85)
    legend("topright",legend=c("Active non-FRT comparator","Passive/usual comparator"),pch=c(15,0),bty="n",cex=.85)
  }
  tiff(file.path(out,"Supplementary_Figure_S3.tif"),width=180,height=150,units="mm",res=600,compression="lzw",type="cairo",pointsize=10,bg="white"); draw(); dev.off()
  png(file.path(out,"Supplementary_Figure_S3.png"),width=180,height=150,units="mm",res=300,type="cairo",pointsize=10,bg="white"); draw(); dev.off()
  cairo_pdf(file.path(out,"Supplementary_Figure_S3.pdf"),width=180/25.4,height=150/25.4,family=family,pointsize=10); draw(); dev.off()
  write.csv(data.frame(effect_id=d$effect_id,study_id=d$study_id,comparator=d$comparator_class,hedges_g=g,standard_error=se),file.path(out,"Funnel_Plot_Data.csv"),row.names=FALSE)
  writeLines(capture.output(sessionInfo()),file.path(out,"SessionInfo.txt")); cat("Funnel checks passed:",out,"\n")
})
