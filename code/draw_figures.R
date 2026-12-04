# Native R publication figures 1-3 and Supplementary Figures S1-S2.
# All statistical inputs and original model functions unchanged. Run with source() from RStudio.
local({
  root <- Sys.getenv('FLYWHEEL_QC_ROOT', unset='')
  stopifnot(dir.exists(root), dir.exists(file.path(root,'inputs')))
  out <- file.path(dirname(root), paste0('Figures_',format(Sys.time(),'%Y%m%d_%H%M%S')))
  if (dir.exists(out)) stop('Output folder already exists; rerun after one second.')
  dir.create(out, recursive=TRUE)
  readin <- function(n) read.csv(file.path(root,'inputs',n), fileEncoding='UTF-8-BOM', check.names=FALSE, stringsAsFactors=FALSE)
  savecsv <- function(x,n) write.csv(x,file.path(out,n),row.names=FALSE,fileEncoding='UTF-8')
  qc <- data.frame(check=character(), observed=character(), expected=character(), status=character())
  ck <- function(label,a,b,tol=0) {
    ok <- if(is.numeric(a)&&is.numeric(b)) length(a)==length(b)&&all(is.finite(a))&&all(is.finite(b))&&all(abs(a-b)<=tol) else identical(as.character(a),as.character(b))
    qc <<- rbind(qc,data.frame(check=label,observed=paste(a,collapse='; '),expected=paste(b,collapse='; '),status=if(ok)'PASS' else 'FAIL'))
    savecsv(qc,'Figure_QC_Checks.csv')
    if(!ok) stop('QC failed: ',label)
    invisible(TRUE)
  }
  # No input record is assigned a historical screening stage by inference.
  pc <- readin('PRISMA_Count_Reconciliation.csv')
  cnt <- function(path,node) { z <- pc$Count[pc$Path==path & pc$Node==node]; stopifnot(length(z)==1L); as.numeric(z) }
  fmt <- function(x) format(x,big.mark=',',scientific=FALSE,trim=TRUE)
  f <- readin('Formal_Search_PRISMA.csv')
  fn <- function(node) { z <- f$count[f$node==node]; stopifnot(length(z)==1L); as.numeric(z) }
  formal <- c(raw=fn('Database records identified'),dup=fn('Duplicate records removed'),screen=fn('Unique records screened'),excluded=fn('Records excluded at title/abstract'),registry=fn('Registry / ongoing records'),secondary=fn('Secondary only — TA-only / not sought for primary'),sought=fn('Reports sought for retrieval'),missing=fn('Reports not retrieved'),assessed=fn('Reports assessed at full text'),full_excluded=fn('Full-text excluded'),retained=fn('Reports retained after full-text assessment'),studies=fn('Primary independent study clusters'))
  ck('Formal freeze',unname(formal),c(467,303,164,111,3,6,44,2,42,1,41,30))
  ck('Formal screening arithmetic',unname(formal['raw']-formal['dup']),unname(formal['screen']))
  ck('Formal retrieval arithmetic',unname(formal['screen']-sum(formal[c('excluded','registry','secondary')])),unname(formal['sought']))
  ck('Formal assessment arithmetic',unname(formal['sought']-formal['missing']),unname(formal['assessed']))
  ck('Formal retained arithmetic',unname(formal['assessed']-formal['full_excluded']),unname(formal['retained']))
  u <- readin('Update_Search_Deduplication.csv'); uu <- u[!duplicated(u$Reconstructed_Cluster_ID),]
  us <- readin('update_screening_decisions.csv')
  upd <- c(raw=nrow(u),dup=nrow(u)-nrow(uu),overlap=sum(uu$Overlaps_Original467=='YES'),screen=sum(uu$Overlaps_Original467=='NO'),excluded=sum(us$consensus_class=='Exclude'),secondary=sum(us$consensus_class=='Secondary'),inc=sum(us$consensus_class=='Include'))
  ck('Update ledger',unname(upd),c(1900,1006,173,721,706,10,5)); ck('Update unique classifications',length(unique(us$record_id)),721); ck('Update classes sum',sum(upd[c('excluded','secondary','inc')]),721)
  ci <- readin('Citation_1744_Reconciled.csv')
  citation <- c(links=cnt('Citation','Raw link occurrences'),repeat_links=cnt('Citation','Repeated seed-direction-work links'),multi_links=cnt('Citation','Multiple links per work ID'),unique=length(unique(ci$OpenAlex_ID)),overlap=sum(ci$Historical_overlap=='Yes'),nonmatch=sum(ci$Historical_overlap=='No'),new=sum(ci$Final_primary_report_disposition=='Included primary report; new independent study'),extra=sum(ci$Final_primary_report_disposition=='Included supplementary numerical report; existing Cabanillas study'))
  ck('Citation ledger',unname(citation),c(3312,103,1465,1744,146,1598,5,1)); ck('Citation dedup arithmetic',unname(citation['links']-citation['repeat_links']-citation['multi_links']),unname(citation['unique']))
  ck('Citation nonmatching other dispositions',sum(ci$Historical_overlap=='No' & !grepl('^Included ',ci$Final_primary_report_disposition)),1592)
  ck('Citation unrecoverable stage count',pc$Count[pc$Path=='Citation' & pc$Node=='Reports sought / assessed / full-text excluded'],'NR')
  ct <- sort(list.files(file.path(root,'inputs'),pattern='^CT0[1-6]_.*\\.csv$')); ck('Registry query files',length(ct),6)
  raw <- lapply(ct,readin); ck('Registry query yields',as.numeric(vapply(raw,nrow,integer(1))),c(51,22,12,1,87,36))
  nct <- unlist(lapply(raw,function(z) trimws(z[['NCT Number']])),use.names=FALSE)
  reg <- readin('Registry_176_Reconciled.csv'); ck('Registry ID correspondence',setequal(nct,reg$NCT_ID),TRUE)
  registry <- c(raw=length(nct),dup=length(nct)-length(unique(nct)),unique=length(unique(nct)),overlap=sum(reg$Prior_database_overlap=='Yes'),nonmatch=sum(reg$Prior_database_overlap=='No exact match found'),new=cnt('Registry','Additional independent eligible studies'))
  ck('Registry ledger',unname(registry),c(209,33,176,5,171,0))
  sm <- readin('Study_Report_Map_35.csv'); s4 <- readin('S4_35Studies_Consensus.csv')
  final <- c(studies=length(unique(sm$Study)),direct=sum(sm$Count_in_primary_report_total==1),ancillary=sum(sm$Count_in_primary_report_total==0),formal=sum(sm$Adds_independent_study==1 & sm$Source=='Formal database search'),update=sum(sm$Adds_independent_study==1 & sm$Source=='Database update'),citation=sum(sm$Adds_independent_study==1 & sm$Source=='Citation search'),quant=sum(s4$Quantitative_status=='Quantitative'),narr=sum(s4$Quantitative_status!='Quantitative'))
  ck('Final report and study mapping',unname(final),c(35,36,7,27,3,5,33,2))
  ck('Final anchor total',sum(sm$Adds_independent_study==1),35)
  original <- unname(formal['studies']+final['update']); retained <- unname(final['formal']+final['update']); removed <- original-retained
  ck('Original / retained / removed',c(original,retained,removed),c(33,30,3))
  ck('Final direct reports',unname(final['studies']+citation['extra']),unname(final['direct']))
  # Frozen effect inputs and original model functions.
  pkgs <- c('metafor','clubSandwich'); absent <- pkgs[!vapply(pkgs,requireNamespace,logical(1),quietly=TRUE)]
  if(length(absent)) stop('Missing R packages: ',paste(absent,collapse=', '))
  source(file.path(root,'00_helpers.R'),local=TRUE,encoding='UTF-8')
  d <- read_effects(file.path(root,'inputs','Primary62.csv'))
  ck('Effect count',nrow(d),62); ck('Quantitative study count',length(unique(d$study_id)),33)
  ck('Unique effect IDs',anyDuplicated(d$effect_id),0)
  arms <- unique(rbind(data.frame(study=as.character(d$study_id),arm=d$arm_frt,n=d$n_frt),data.frame(study=as.character(d$study_id),arm=d$arm_comparator,n=d$n_comparator)))
  ck('Analytic arms',nrow(arms),74); ck('Analytic arm total',sum(arms$n),858); ck('Unique study-arm keys',anyDuplicated(arms[,c('study','arm')]),0)
  vi <- morris_vi(d$hedges_g,d$n_frt,d$n_comparator,.70)
  ck('Sampling variance recalculation',max(abs(vi-d$sampling_variance_r0_70)),0,1e-10)
  p <- readin('Figure2_Plot_Data.csv'); idx <- match(p$effect_id,as.character(d$effect_id))
  ck('Figure 2 effect alignment',length(idx)==62L&&!anyNA(idx)&&!anyDuplicated(idx),TRUE)
  for(k in c('study_id','comparator_class','working_overall','arm_frt','arm_comparator')) ck(paste('Figure 2',k),as.character(p[[k]]),as.character(d[[k]][idx]))
  for(k in c('n_frt','n_comparator','distance_m','hedges_g')) ck(paste('Figure 2',k),p[[k]],d[[k]][idx],1e-10)
  p$g <- d$hedges_g[idx]; p$lo <- p$g-1.96*sqrt(vi[idx]); p$hi <- p$g+1.96*sqrt(vi[idx])
  ck('Figure 2 lower CI',p$lo,p$ci_lower_conventional,1e-10); ck('Figure 2 upper CI',p$hi,p$ci_upper_conventional,1e-10)
  ck('Comparator counts',c(sum(p$comparator_class=='active_non_FRT'),sum(p$comparator_class=='passive_or_usual')),c(35,27))
  ck('High or Serious effect rows',sum(p$working_overall %in% c('High','Serious')),9)
  # Figure 3: independent refits using original statistical model, not rounded values.
  truth <- function(x) tolower(as.character(x)) %in% c('true','yes','1','t')
  subd <- function(i) droplevels(d[i,])
  scenarios <- list(Mechanical62=d,Mechanical_RCT_only=subd(truth(d$randomized_trial)),Mechanical_RoB_restricted_working=subd(truth(d$rob_restricted_working)),Exclude_documented_offset_ge1m=subd(d$start_offset_ge_1m!='yes'),Active_comparator_only=subd(d$comparator_class=='active_non_FRT'),Passive_usual_comparator_only=subd(d$comparator_class=='passive_or_usual'))
  fit_one <- function(x) {
    V <- make_V(x,.70,.70); eig <- min(eigen(V,symmetric=TRUE,only.values=TRUE)$values)
    stopifnot(is.finite(eig),eig>1e-10,max(abs(diag(V)-morris_vi(x$hedges_g,x$n_frt,x$n_comparator,.70)))<1e-10)
    z <- fit_model(x,V); cbind(primary_summary(z,x),tau2_between=z$fit$sigma2[1],tau2_within=z$fit$sigma2[2],Q_E=z$fit$QE,Q_E_df=nrow(x)-z$fit$p,Q_E_p=z$fit$QEp,min_eigen_V=eig)
  }
  q <- do.call(rbind,lapply(names(scenarios),function(n){message('Refitting ',n); cbind(scenario=n,fit_one(scenarios[[n]]))}))
  ref <- readin('Native_Main_and_Sensitivity.csv'); ix <- match(q$scenario,ref$scenario); stopifnot(!anyNA(ix),!anyDuplicated(ix))
  metrics <- setdiff(names(q),'scenario'); tol <- setNames(rep(1e-6,length(metrics)),metrics); tol[c('effects','study_clusters','Q_E_df')] <- 0; tol['df'] <- 1e-5; tol['generalized_I2'] <- 1e-4
  cmp <- do.call(rbind,lapply(metrics,function(k) data.frame(scenario=q$scenario,metric=k,native=q[[k]],archived=ref[[k]][ix],difference=abs(q[[k]]-ref[[k]][ix]),tolerance=tol[[k]])))
  cmp$status <- ifelse(is.finite(cmp$difference)&cmp$difference<=cmp$tolerance,'PASS','FAIL'); savecsv(cmp,'Figure3_Model_Comparison.csv')
  ck('Six-model full-precision comparison',all(cmp$status=='PASS'),TRUE)
  ck('Figure 3 effects',q$effects,c(62,59,53,53,35,27)); ck('Figure 3 studies',q$study_clusters,c(33,31,28,28,24,15))
  savecsv(p,'Figure2_Plot_Data_R.csv'); savecsv(q,'Figure3_Plot_Data_R.csv'); m <- q[1,]
  writeLines(capture.output(sessionInfo()),file.path(out,'SessionInfo.txt'))
  # Study-level consensus; align the frozen effect labels to exact S4 study keys.
  key <- function(z) trimws(gsub("’", "'", gsub('†','',gsub(' et al.', '',z,fixed=TRUE),fixed=TRUE),fixed=TRUE))
  k <- key(p$plot_label); k[k=='Cabanillas / Muñoz'] <- 'Cabanillas, 2020'
  si <- match(k,key(s4$Study)); stopifnot(!anyNA(si))
  ck('Study-level S4 mapping',length(unique(si)),33)
  ck('S4 overall agrees with every effect',as.character(p$working_overall),as.character(s4$Working_overall[si]))
  ck('S4 mapped studies quantitative',all(s4$Quantitative_status[si]=='Quantitative'),TRUE)
  p$publication_study <- paste0(s4$Study[si],ifelse(s4$Tool[si]=='ROBINS-I (2016)','†',''))
  p$publication_study[k=='Cabanillas, 2020'] <- 'Cabanillas et al., 2020 /\nMuñoz González, 2018'
  p$rob_tool <- s4$Tool[si]
  ck('RoB 2 and ROBINS-I counts',c(sum(s4$Tool=='RoB 2'),sum(s4$Tool=='ROBINS-I (2016)')),c(33,2))
  ck('Overall judgments',c(sum(s4$Working_overall=='Some concerns'),sum(s4$Working_overall=='High'),sum(s4$Working_overall=='Serious')),c(29,4,2))
  r2 <- s4[s4$Tool=='RoB 2',]; ri <- s4[s4$Tool=='ROBINS-I (2016)',]
  d2 <- c(paste0('D',1:5),'Working_overall'); di <- c(paste0('D',1:7),'Working_overall')
  levels2 <- c('Low','Some concerns','High'); levelsi <- c('Low','Moderate','Serious','Critical','No information')
  ck('RoB 2 domain judgments valid',all(unlist(r2[d2],use.names=FALSE)%in%levels2),TRUE)
  ck('ROBINS-I domain judgments valid',all(unlist(ri[di],use.names=FALSE)%in%levelsi),TRUE)
  ck('Unique S4 studies',anyDuplicated(s4$Study),0)
  savecsv(p,'Figure2_Plot_Data_R.csv')
  # Native grid: physical point dimensions, no font shrinking, no additional R packages.
  library(grid)
  if(!capabilities('cairo')) stop('Cairo support is required for TIFF/PNG/PDF.')
  W <- 180/25.4*72; ink <- '#171717'; muted <- '#666666'; light <- '#E4EBF2'; pi_col <- '#808080'; ref_col <- '#9A793E'
  family <- if(.Platform$OS.type=='windows') 'Arial' else 'sans'
  gp <- function(size=8,bold=FALSE,col=ink,...) gpar(fontfamily=family,fontsize=size,fontface=if(bold)'bold' else 'plain',col=col,lineheight=1.02,...)
  # Use differentiated statistical line weights. lwd units are nominally 0.75 pt.
  # Fine strokes intentionally do not meet the generic Frontiers 2 pt guideline.
  H <- 0
  text_count <- 0L
  canvas <- function(w,h) { grid.newpage(); pushViewport(viewport(x=0,y=1,just=c('left','top'),width=unit(w,'bigpts'),height=unit(h,'bigpts'),xscale=c(0,w),yscale=c(0,h),clip='off')); H <<- h }
  X <- function(x) unit(x,'native'); Y <- function(y) unit(H-y,'native')
  width_text <- function(s,size=8,bold=FALSE) {
    v <- strsplit(as.character(s),'\n',fixed=TRUE)[[1]]; if(!length(v))return(0)
    max(vapply(v,function(z)convertWidth(grobWidth(textGrob(z,gp=gp(size,bold))),'bigpts',valueOnly=TRUE),numeric(1)))
  }
  wrap_text <- function(s,w,size=8,bold=FALSE) {
    if(is.na(s)) stop('Missing label')
    out <- character()
    for(z in strsplit(as.character(s),'\n',fixed=TRUE)[[1]]) {
      words <- strsplit(z,' +')[[1]]; cur <- ''
      for(word in words) {
        trial <- if(nzchar(cur)) paste(cur,word) else word
        if(nzchar(cur)&&width_text(trial,size,bold)>w) {out <- c(out,cur); cur <- word} else cur <- trial
      }
      if(nzchar(cur)) out <- c(out,cur)
    }
    if(!length(out)) return('')
    if(any(vapply(out,width_text,numeric(1),size=size,bold=bold)>w+.1)) stop('Unbreakable label exceeds column: ',s)
    paste(out,collapse='\n')
  }
  txt <- function(x,y,s,size=8,bold=FALSE,just='left',col=ink,rot=0,maxw=NULL) {
    stopifnot(size>=8)
    s <- as.character(s)
    if(!is.null(maxw)&&width_text(s,size,bold)>maxw+.25) stop('Text exceeds column: ',s)
    # Measure text on each real output device, including rotation. No silent clipping.
    g <- textGrob(s,gp=gp(size,bold,col))
    tw <- width_text(s,size,bold)
    th <- convertHeight(grobHeight(g),'bigpts',valueOnly=TRUE)
    if(abs(rot) %% 180 == 90) {tmp <- tw; tw <- th; th <- tmp}
    left <- switch(just,left=x,right=x-tw,centre=x-tw/2,center=x-tw/2)
    if(is.null(left)) stop('Unknown justification: ',just)
    if(left<1.5 || left+tw>W-1.5 || y-th/2<1.5 || y+th/2>H-5) {
      stop(sprintf('Text outside safe canvas: %s (x=%.1f, y=%.1f)',s,x,y))
    }
    text_count <<- text_count+1L
    grid.text(s,x=X(x),y=Y(y),just=c(just,'centre'),rot=rot,gp=gp(size,bold,col))
  }
  line <- function(x,y,col=ink,lwd=.8,lty=1,arrowed=FALSE) grid.lines(X(x),Y(y),gp=gpar(col=col,fill=col,lwd=lwd,lty=lty,lineend='butt',linejoin='mitre'),arrow=if(arrowed) arrow(length=unit(2.1,'mm'),type='closed',angle=23) else NULL)
  flow_line <- line
  flow_box <- function(x,y,w,h,s='',fill='white',size=8,bold=FALSE,dashed=FALSE,rot=0) {
    grid.rect(X(x+w/2),Y(y+h/2),width=unit(w,'native'),height=unit(h,'native'),gp=gpar(fill=fill,col=ink,lwd=.85,lty=if(dashed)2 else 1))
    if(nzchar(s)) {
      if(rot==0) {
        s <- wrap_text(s,w-6,size,bold)
        gh <- convertHeight(grobHeight(textGrob(s,gp=gp(size,bold))),'bigpts',valueOnly=TRUE)
        if(gh>h-3) stop('Flow box too short: ',s)
      } else if(width_text(s,size,bold)>h-4) stop('Stage text exceeds bar: ',s)
      txt(x+w/2,y+h/2,s,size,bold,'centre',rot=rot)
    }
  }
  bg <- function(x,y,w,h,fill='#F3F3F3') grid.rect(X(x+w/2),Y(y+h/2),width=unit(w,'native'),height=unit(h,'native'),gp=gpar(fill=fill,col=NA))
  number <- function(x) sprintf('%.3f',x)
  ci_string <- function(g,l,u) paste0(number(g),' [',number(l),', ',number(u),']')
  pair <- function(l,u) paste0('[',number(l),', ',number(u),']')
  point <- function(x,y,filled=TRUE,size=4.5) grid.rect(X(x),Y(y),width=unit(size,'bigpts'),height=unit(size,'bigpts'),gp=gpar(fill=if(filled)ink else 'white',col=ink,lwd=.85))
  diamond <- function(xl,xm,xu,y,h=4.2) grid.polygon(X(c(xl,xm,xu,xm)),Y(c(y,y-h,y,y+h)),gp=gpar(fill=ink,col=ink,lwd=.6))
  capped <- function(xl,xu,y,col=pi_col,lwd=.8,cap=2.8) {line(c(xl,xu),rep(y,2),col,lwd);line(rep(xl,2),c(y-cap,y+cap),col,lwd);line(rep(xu,2),c(y-cap,y+cap),col,lwd)}
  rob_col <- c('Low'='#2E9254','Some concerns'='#E7A017','High'='#542C2C','Moderate'='#E7A017','Serious'='#542C2C','Critical'='#861724','No information'='#999999')
  rob_symbol <- c('Low'='+','Some concerns'='!','High'='×','Moderate'='!','Serious'='×','Critical'='×','No information'='?')
  rob <- function(x,y,r,rad=3.7) {
    stopifnot(r%in%names(rob_col)); grid.circle(X(x),Y(y),r=unit(rad,'bigpts'),gp=gpar(fill=rob_col[[r]],col=NA))
    txt(x,y+.05,rob_symbol[[r]],8,TRUE,'centre','white')
  }
  xaxis <- function(map,ticks,y,lab=TRUE,bounds=range(ticks)) {
    line(map(bounds),rep(y,2));for(t in ticks){line(rep(map(t),2),c(y,y+3));txt(map(t),y+9,format(round(t,2),trim=TRUE),8,just='centre')}
    if(lab) txt(mean(map(bounds)),y+20,'Hedges’ g',8,just='centre')
  }
  directions <- function(map,y,lo,hi) {txt(map(0)-4,y,'Favors comparator',8,just='right');txt(map(0)+4,y,'Favors FRT',8)}
  draw1 <- function() {
    scale_y <- .94
    canvas(W,782*scale_y)
    # Local wrappers scale vertical geometry, not text or stroke sizes.
    box <- function(x,y,w,h,s='',fill='white',size=8,bold=FALSE,dashed=FALSE,rot=0)
      flow_box(x,y*scale_y,w,h*scale_y,s,fill,max(size,8),bold,dashed,rot)
    line <- function(x,y,...) flow_line(x,y*scale_y,...)
    arrowline <- function(x,y,dashed=FALSE) line(x,y,lty=if(dashed)2 else 1,arrowed=TRUE)
    # Header and stage bars preserve the approved layout.
    box(4,40,19,86,'Identification',light,8.2,TRUE,rot=90)
    box(4,137,19,107,'Screening',light,8.2,TRUE,rot=90)
    box(4,257,19,174,'Eligibility',light,8.2,TRUE,rot=90)
    box(4,447,19,205,'Revision searches',light,8.2,TRUE,rot=90)
    box(4,685,19,85,'Included',light,8.2,TRUE,rot=90)
    box(32,7,228,23,'Formal database search (26 Aug 2026)',light,9,TRUE)
    box(277,7,228,23,'Database update (1 Sep 2026)',light,9,TRUE)
    box(32,40,228,47,paste0('Records identified (n = ',fmt(formal['raw']),')\nPubMed (77); Embase (72); Scopus (112)\nWeb of Science (141); SPORTDiscus (65)'),size=8.2)
    box(277,40,228,47,paste0('Records identified (n = ',fmt(upd['raw']),')\nPubMed (618); Embase (570); Scopus (267)\nWeb of Science (293); SPORTDiscus (152)'),size=8.2)
    box(157,97,103,29,paste0('Duplicates removed\n(n = ',fmt(formal['dup']),')'))
    box(402,94,103,35,paste0('Duplicates (',fmt(upd['dup']),')\nPrior overlap (',fmt(upd['overlap']),')'))
    box(32,137,110,28,paste0('Records screened\n(n = ',fmt(formal['screen']),')'))
    box(157,137,103,28,paste0('Records excluded\n(n = ',fmt(formal['excluded']),')'))
    box(277,137,110,28,paste0('New records classified\n(n = ',fmt(upd['screen']),')'))
    box(402,137,103,28,paste0('Exclude (',fmt(upd['excluded']),')\nSecondary (',fmt(upd['secondary']),')'))
    box(157,176,103,33,paste0('Not sought (n = ',sum(formal[c('registry','secondary')]),')\nRegistry/ongoing (',formal['registry'],')\nSecondary only (',formal['secondary'],')'),size=7.7)
    box(32,218,110,26,paste0('Reports sought\n(n = ',formal['sought'],')'))
    box(157,218,103,26,paste0('Reports not retrieved\n(n = ',formal['missing'],')'))
    box(277,218,110,26,paste0('Include (n = ',upd['inc'],')'))
    box(402,218,103,26,paste0('Flying / maximal-speed\nevidence (',upd['inc']-final['update'],')'),size=7.8)
    box(32,257,110,29,paste0('Reports assessed\n(n = ',formal['assessed'],')'))
    box(157,257,103,29,paste0('Reports excluded (n = ',formal['full_excluded'],')\nChange-of-direction test'),size=7.6)
    box(32,299,110,32,paste0('Reports retained (n = ',formal['retained'],')\n',formal['studies'],' study clusters'))
    box(277,299,110,32,paste0(final['update'],' eligible\nstudy clusters'))
    box(32,349,473,27,paste0('Studies in original review (n = ',original,')'),light,9,TRUE)
    box(32,395,114,36,paste0('Previously included\nstudies retained\n(n = ',retained,')'))
    box(162,395,343,36,paste0('Not retained (n = ',removed,')\nMotor-driven device (1); device eligibility unconfirmed (2)'))
    box(162,447,163,27,'Citation searching (OpenAlex)',light,8.5,TRUE)
    box(342,447,163,27,'ClinicalTrials.gov (30 Nov 2026)',light,8.3,TRUE)
    box(162,487,163,49,paste0('Citation links (',fmt(citation['links']),')\nUnique work IDs (',fmt(citation['unique']),')\nPrior-search overlap (',fmt(citation['overlap']),')'))
    box(342,487,163,49,paste0('Registry records (',registry['raw'],')\nDuplicates (',registry['dup'],')\nUnique NCT IDs (',registry['unique'],')\nPrior-search overlap (',registry['overlap'],')'))
    box(162,549,163,39,paste0('Nonmatching work IDs (n = ',fmt(citation['nonmatch']),')\nStage-specific counts\nnot fully recoverable'),dashed=TRUE)
    box(342,549,163,39,paste0('Nonmatching NCT IDs (n = ',registry['nonmatch'],')\nStage-specific counts\nnot fully recoverable'),dashed=TRUE)
    box(162,606,163,46,paste0('New studies (n = ',citation['new'],')\nAdditional result report (n = ',citation['extra'],')'))
    box(342,606,163,46,paste0('No additional confirmed\neligible independent study\n(n = ',registry['new'],')'))
    box(32,685,473,38,paste0('Studies included (n = ',final['studies'],')\nDirect evidence reports (',final['direct'],'); ancillary records (',final['ancillary'],')'),light,9,TRUE)
    box(32,739,473,31,paste0('Quantitative synthesis: ',final['quant'],' studies (',nrow(d),' effect estimates)\nNarrative synthesis only: ',final['narr'],' studies'),size=9)
    # Connectors are orthogonal, with arrows only at receiving nodes.
    arrowline(c(87,87),c(87,137)); arrowline(c(87,157),c(111.5,111.5))
    arrowline(c(332,332),c(87,137)); arrowline(c(332,402),c(111.5,111.5))
    arrowline(c(142,157),c(151,151)); arrowline(c(387,402),c(151,151))
    arrowline(c(87,87),c(165,218)); arrowline(c(87,157),c(192.5,192.5)); arrowline(c(142,157),c(231,231))
    arrowline(c(87,87),c(244,257)); arrowline(c(142,157),c(271.5,271.5)); arrowline(c(87,87),c(286,299))
    arrowline(c(332,332),c(165,218)); arrowline(c(387,402),c(231,231)); arrowline(c(332,332),c(244,299))
    line(c(87,87,332,332),c(331,340,340,331)); arrowline(c(268.5,268.5),c(340,349))
    line(c(268.5,268.5),c(376,386)); arrowline(c(268.5,89,89),c(386,386,395)); arrowline(c(268.5,333.5,333.5),c(386,386,395))
    arrowline(c(243.5,243.5),c(474,487)); arrowline(c(423.5,423.5),c(474,487))
    arrowline(c(243.5,243.5),c(536,549),TRUE); arrowline(c(423.5,423.5),c(536,549),TRUE)
    arrowline(c(243.5,243.5),c(588,606),TRUE); arrowline(c(423.5,423.5),c(588,606),TRUE)
    line(c(89,89,268.5),c(431,668,668)); line(c(243.5,243.5),c(652,668)); arrowline(c(268.5,268.5),c(668,685))
    arrowline(c(268.5,268.5),c(723,739)); popViewport()
  }
  # Figure 2: preserve original author-year groups and overall RoB icons on every effect row.
  block <- match(p$study_id,unique(p$study_id)); stopifnot(all(diff(block)>=0))
  first <- !duplicated(block)
  # Measure the actual font once, in points; only wrap, never shrink.
  tmp <- tempfile(fileext='.pdf'); cairo_pdf(tmp,width=W/72,height=10,family=family)
  study_text <- vapply(p$publication_study,wrap_text,character(1),w=122,size=8)
  comp_text <- vapply(p$comparator_label,wrap_text,character(1),w=98,size=8)
  nlines <- function(z) lengths(strsplit(z,'\n',fixed=TRUE))
  row_h <- 9.5 + 9.0*(pmax(ifelse(first,nlines(study_text),1L),nlines(comp_text))-1L)
  dev.off();unlink(tmp)
  row_top <- 30+c(0,head(cumsum(row_h),-1))+(block-1)*.40
  y2 <- row_top+row_h/2; end2 <- max(row_top+row_h)
  pooled_y <- end2+13; pi_y <- pooled_y+13; axis_y <- pi_y+17; h2 <- axis_y+48
  # 260 mm is a local upper guard, not a guarantee of the journal's final page fit.
  ck('Figure 2 physical height <= 260 mm',h2/72*25.4<=260,TRUE)
  limits2 <- c(-2,3.2)
  ck('Figure 2 all CIs and PI inside axis',min(c(p$lo,m$pi_lower))>=limits2[1] && max(c(p$hi,m$pi_upper))<=limits2[2],TRUE)
  draw2 <- function() {
    canvas(W,h2)
    txt(4,15,'Study',8.5,TRUE);txt(128,15,'Comparator',8.5,TRUE)
    txt(237,15,'Distance\n(m)',8,TRUE,'centre');txt(263,15,'n\n(FRT/C)',8,TRUE,'centre')
    txt(440,15,'g [95% CI]',8.5,TRUE,'centre');txt(499,15,'RoB',8.5,TRUE,'centre')
    line(c(3,W-3),c(26,26),lwd=1)
    lim <- limits2
    map <- function(x) 282+(x-lim[1])/diff(lim)*110
    line(rep(map(0),2),c(27,axis_y),ink,.65)
    for(i in seq_len(nrow(p))) {
      y <- y2[i]
      if(first[i]&&i>1) line(c(3,W-3),rep(row_top[i]-.3,2),'#D4D4D4',.5)
      if(first[i]) txt(4,y,study_text[i],8,maxw=122)
      txt(128,y,comp_text[i],8,maxw=98)
      txt(237,y,p$distance_m[i],8,just='centre');txt(263,y,paste(p$n_frt[i],p$n_comparator[i],sep='/'),8,just='centre')
      line(c(map(p$lo[i]),map(p$hi[i])),rep(y,2),ink,.7)
      point(map(p$g[i]),y,p$comparator_class[i]=='active_non_FRT',4.1)
      txt(395,y,ci_string(p$g[i],p$lo[i],p$hi[i]),8,maxw=94)
      rob(499,y,p$working_overall[i],4.0)
    }
    line(c(3,W-3),rep(end2+4,2),lwd=1)
    txt(4,pooled_y,'Pooled estimate (62 effects, 33 study clusters)',8,TRUE,maxw=275)
    diamond(map(m$ci_lower),map(m$estimate),map(m$ci_upper),pooled_y,4.3)
    txt(395,pooled_y,ci_string(m$estimate,m$ci_lower,m$ci_upper),8,TRUE,maxw=94)
    txt(4,pi_y,'95% prediction interval',8)
    capped(map(m$pi_lower),map(m$pi_upper),pi_y,ink,1,3)
    txt(395,pi_y,pair(m$pi_lower,m$pi_upper),8,maxw=94)
    p_label <- if(m$p_value<.001) 'p < 0.001' else paste0('p = ',sprintf('%.3f',m$p_value))
    txt(4,axis_y-5,paste0('Generalized I² = ',sprintf('%.1f',m$generalized_I2),'%; overall effect ',p_label),8,maxw=275)
    xaxis(map,-2:3,axis_y,bounds=lim)
    directions(map,axis_y+31,lim[1],lim[2])
    # Two compact legend rows. The dagger definition remains in the caption only.
    point(6,axis_y+19,TRUE,4.5);txt(13,axis_y+19,'Active non-FRT comparator',8,maxw=112)
    point(133,axis_y+19,FALSE,4.5);txt(140,axis_y+19,'Passive/usual comparator',8,maxw=100)
    rob(6,axis_y+34,'Some concerns');txt(13,axis_y+34,'Some concerns',8,maxw=82)
    rob(100,axis_y+34,'High');txt(107,axis_y+34,'High (RoB 2) / Serious (ROBINS-I)',8,maxw=140)
    popViewport()
  }
  # Figure 3: original black diamond / hollow squares / grey PI / direction labels.
  h3 <- 260; y3 <- c(46,83,106,129,167,190)
  lab <- c('Mechanical FRT','Randomized trials only','Excluding High/Serious RoB','Excluding documented\nstart offsets ≥1 m','Active non-FRT comparator','Passive/usual comparator')
  draw3 <- function() {
    canvas(W,h3)
    txt(4,15,'Analysis',8.5,TRUE);txt(157,15,'Effects /\nclusters',8,TRUE,'centre')
    txt(378,15,'g [95% CI]',8.5,TRUE,'centre');txt(470,15,'95% PI',8.5,TRUE,'centre')
    line(c(3,W-3),c(27,27),lwd=1)
    txt(4,35,'Primary analysis',8.5,TRUE);txt(4,66,'Sensitivity analyses',8.5,TRUE);txt(4,150,'Comparator subgroups',8.5,TRUE)
    lim <- c(-.8,1.2);stopifnot(min(q$pi_lower)>=lim[1],max(q$pi_upper)<=lim[2])
    map <- function(x) 184+(x-lim[1])/diff(lim)*142
    line(rep(map(0),2),c(30,207),ink,.75);line(rep(map(.2),2),c(30,207),ref_col,.8,3)
    for(i in seq_len(nrow(q))) {
      y <- y3[i];txt(8,y,wrap_text(lab[i],126,8,i==1),8,i==1)
      txt(157,y,paste(q$effects[i],q$study_clusters[i],sep=' / '),8,i==1,'centre')
      capped(map(q$pi_lower[i]),map(q$pi_upper[i]),y,pi_col,.9,3)
      if(i==1) diamond(map(q$ci_lower[i]),map(q$estimate[i]),map(q$ci_upper[i]),y,4.7) else {line(c(map(q$ci_lower[i]),map(q$ci_upper[i])),rep(y,2),ink,2.1);point(map(q$estimate[i]),y,FALSE,5)}
      txt(330,y,ci_string(q$estimate[i],q$ci_lower[i],q$ci_upper[i]),8,i==1,maxw=96)
      txt(430,y,pair(q$pi_lower[i],q$pi_upper[i]),8,i==1,maxw=77)
    }
    xaxis(map,seq(-.8,1.2,.4),207);directions(map,238,-.8,1.2)
    line(c(5,22),c(219,219),ink,2);txt(26,219,'CR2 95% CI',8)
    capped(5,22,231,pi_col,.85,2.4);txt(26,231,'95% prediction interval',8)
    line(c(5,22),c(243,243),ref_col,.8,3);txt(26,243,'Post hoc reference (g = 0.20)',8)
    popViewport()
  }
  # Supplementary Figures S1–S2: separate domains and unweighted study-level summaries.
  # All included studies (including two narrative-only studies); never weight by number of effects.
  domain2 <- c('Randomization process','Deviations from intended interventions','Missing outcome data','Measurement of the outcome','Selection of the reported result','Overall risk of bias')
  domaini <- c('Confounding','Selection of participants','Classification of interventions','Deviations from intended interventions','Missing data','Measurement of outcomes','Selection of the reported result','Overall risk of bias')
  rob_counts <- function(z,cols,lev,tool) do.call(rbind,lapply(seq_along(cols),function(j){n <- as.integer(table(factor(z[[cols[j]]],levels=lev)));data.frame(tool=tool,domain=if(j==length(cols))'Overall' else cols[j],judgment=lev,studies=n,percent=100*n/nrow(z))}))
  savecsv(rbind(rob_counts(r2,d2,levels2,'RoB 2'),rob_counts(ri,di,levelsi,'ROBINS-I (2016)')),'Supplementary_RoB_Domain_Counts.csv')
  savecsv(s4[,c('Study','Tool','D1','D2','D3','D4','D5','D6','D7','Working_overall','Quantitative_status')],'Supplementary_RoB_Plot_Data.csv')
  rob_layout <- function(z,cols) {
    N <- nrow(z); K <- length(cols)
    top <- 32+(N-1)*11.5+23
    ay <- top+14+(K-1)*12+10
    ly <- ay+24; dy <- ly+15
    last_domain <- dy+(ceiling(K/2)-1)*15
    note_y <- if(any(z$Quantitative_status!='Quantitative')) last_domain+18 else NA_real_
    list(h=if(is.na(note_y)) last_domain+14 else note_y+14, note_y=note_y)
  }
  rob_height <- function(z,cols) rob_layout(z,cols)$h
  draw_rob <- function(z,cols,lev,definitions,tool) {
    z <- z[order(z$Study),]; N <- nrow(z); K <- length(cols); rl <- rob_layout(z,cols); h <- rl$h; canvas(W,h)
    xx <- seq(216,490,length.out=K); yy <- 32+(seq_len(N)-1)*11.5
    txt(5,16,'Study',8.5,TRUE);for(j in seq_len(K))txt(xx[j],16,if(j==K)'Overall' else cols[j],8,TRUE,'centre')
    line(c(3,W-3),c(24,24),lwd=.9)
    for(i in seq_len(N)) {
      if(i%%2==0) bg(3,yy[i]-5.5,W-6,11)
      txt(5,yy[i],paste0(z$Study[i],if(z$Quantitative_status[i]!='Quantitative')' *' else ''),8,maxw=190)
      for(j in seq_len(K))rob(xx[j],yy[i],z[[cols[j]]][i],4.2)
    }
    top <- max(yy)+23;line(c(3,W-3),rep(top-10,2),lwd=.85)
    txt(5,top,paste0('Study-level distribution (unweighted; n = ',N,')'),8.5,TRUE)
    x0 <- 120; bw <- 360
    for(j in seq_len(K)) {
      y <- top+14+(j-1)*12;txt(5,y,if(j==K)'Overall' else cols[j],8)
      pct <- 100*as.integer(table(factor(z[[cols[j]]],levels=lev)))/N; x <- x0
      for(k in seq_along(lev)) {b <- bw*pct[k]/100;if(b>0){bg(x,y-4.3,b,8.6,rob_col[[lev[k]]]);if(b>=28)txt(x+b/2,y,paste0(sprintf('%.0f',pct[k]),'%'),8,TRUE,'centre',if(lev[k]%in%c('Some concerns','Moderate','No information'))ink else 'white');x <- x+b}}
      grid.rect(X(x0+bw/2),Y(y),width=unit(bw,'bigpts'),height=unit(8.6,'bigpts'),gp=gpar(fill=NA,col=ink,lwd=.45))
    }
    ay <- top+14+(K-1)*12+10;line(c(x0,x0+bw),rep(ay,2),lwd=.6)
    for(v in seq(0,100,25)){x<-x0+bw*v/100;line(rep(x,2),c(ay,ay+3));txt(x,ay+9,paste0(v,'%'),8,just='centre')}
    ly <- ay+24; pos <- 5
    for(r in lev){rob(pos+4,ly,r);txt(pos+11,ly,r,8);pos<-pos+18+width_text(r,8)}
    # Domain labels are in the caption as well; show two columns here.
    dy <- ly+15
    for(j in seq_len(K)) {col <- (j-1)%%2;row <- (j-1)%/%2;label <- paste0(if(j==K)'Overall' else cols[j],': ',definitions[j]);txt(5+col*253,dy+row*15,wrap_text(label,245,8),8)}
    if(!is.na(rl$note_y))txt(5,rl$note_y,'* Eligible study included in narrative synthesis only.',8)
    popViewport()
  }
  export <- function(fun,name,w,h) {
    for(ext in c('pdf','tif','png')) {
      path <- file.path(out,paste0(name,'.',ext))
      if(ext=='pdf') cairo_pdf(path,width=w/72,height=h/72,family=family,bg='white')
      if(ext=='tif') tiff(path,width=w/72,height=h/72,units='in',res=600,compression='lzw',type='cairo',bg='white')
      if(ext=='png') png(path,width=w/72,height=h/72,units='in',res=300,type='cairo',bg='white')
      tryCatch(fun(),finally=dev.off());stopifnot(file.exists(path),file.info(path)$size>1000)
    }
  }
  export(draw1,'Figure1',W,782*.94)
  export(draw2,'Figure2',W,h2)
  export(draw3,'Figure3',W,h3)
  export(function()draw_rob(r2,d2,levels2,domain2,'RoB 2'),'Supplementary_Figure_S1',W,rob_height(r2,d2))
  export(function()draw_rob(ri,di,levelsi,domaini,'ROBINS-I (2016)'),'Supplementary_Figure_S2',W,rob_height(ri,di))
  ck('All rendered text passed safe canvas check',text_count>0L,TRUE)
  ck('Five figures in three formats',length(list.files(out,pattern='^(Figure[123]|Supplementary_Figure_S[12])\\.(pdf|tif|png)$')),15)
  savecsv(data.frame(figure=c('Figure1','Figure2','Figure3','Supplementary_Figure_S1','Supplementary_Figure_S2'),width_mm=180,height_mm=c(782*.94,h2,h3,rob_height(r2,d2),rob_height(ri,di))/72*25.4,tiff_dpi=600,minimum_font_pt=8,line_style="Differentiated line weights; generic 2 pt minimum not certified"),'Figure_Physical_Specifications.csv')
  writeLines(c(
    'Figure 1. Study selection flow diagram. The original five-database search (26 August 2026) and update search (1 September 2026) are followed by reassessment of eligibility and independent citation and ClinicalTrials.gov searches during revision. Dashed boxes and arrows indicate incomplete historical stage-specific counts. The 1,592 other nonmatching OpenAlex work IDs were not in the direct evidence report set; this is not a full-text exclusion count. Of 33 originally included studies, 30 remained eligible after mechanical-device reassessment; five additional independent studies were identified by citation searching. ClinicalTrials.gov added no confirmed eligible independent study. Thirty-six direct evidence reports correspond to 35 eligible study clusters; seven ancillary linked records are listed separately in Supplementary Material S2.12.',
    'Figure 2. Forest plot of 62 standing-start linear sprint effect estimates from 33 study clusters. Positive Hedges’ g favors FRT. Individual estimates use conventional sampling-variance 95% confidence intervals (pre–post r = 0.70); the diamond represents the three-level REML pooled effect with study-clustered CR2 95% confidence interval. The horizontal capped line below the diamond is the model-based 95% prediction interval. Filled and open squares indicate active non-FRT and passive/usual comparators, respectively; marker size is constant and does not indicate statistical weight. Orange ! denotes Some concerns; dark red × denotes High (RoB 2) or Serious (ROBINS-I). The overall risk-of-bias judgment for the prespecified primary sprint result is repeated for effects from the same study; each effect was not assessed separately. FRT, flywheel resistance training; C, comparator; RT, resistance training; PS, ProSquat; PC2, Propulley C2; PTG, preplanned FRT arm; UTG, unexpected/unanticipated FRT arm; † nonrandomized controlled study. Cabanillas et al. (2020) and Muñoz González (2018) form one study cluster.',
    'Figure 3. Pooled estimates for primary, sensitivity and comparator analyses. The diamond indicates the primary estimate; open squares indicate other model estimates. Thick black lines represent study-clustered CR2 95% confidence intervals and thin gray capped lines represent model-based 95% prediction intervals. The dotted line at g = 0.20 represents the post hoc practical reference, not an established threshold of meaningful improvement. Effects and study clusters are counted separately. The analysis excluding documented start offsets ≥1 m retains studies with unreported offsets. Multi-arm studies can contribute to both comparator subgroups. RoB, risk of bias.',
    'Supplementary Figure S1. RoB 2 domain-level and overall judgments for the prespecified primary sprint result in 33 randomized studies. The distribution uses equal study weights (n = 33), including narrative-only studies. * Eligible study included in narrative synthesis only. Domains: D1 randomization process; D2 deviations from intended interventions; D3 missing outcome data; D4 measurement of the outcome; D5 selection of the reported result.',
    'Supplementary Figure S2. ROBINS-I (2016) domain-level and overall judgments for the prespecified primary sprint result in two nonrandomized studies. The distribution uses equal study weights (n = 2). Domains: D1 confounding; D2 selection of participants; D3 classification of interventions; D4 deviations from intended interventions; D5 missing data; D6 measurement of outcomes; D7 selection of the reported result.'),file.path(out,'Figure_Caption_Notes.txt'),useBytes=TRUE)
  writeLines(c('PASS: all numerical and input alignment checks completed.','Scope: six-model original REML/CR2 refit; not a new 15-model audit or RoBMA analysis.','Study-level RoB consensus used without alteration.','Historical stage-specific counts not imputed.','All text positions checked on each output device. Differentiated line weights; generic 2 pt minimum not certified. Physical page layout depends on final publication scaling.',paste('Output:',out)),file.path(out,'Figure_QC_Summary.txt'))
  message('Finished: ',out)
  if(interactive()&&.Platform$OS.type=='windows') shell.exec(normalizePath(out))
})
