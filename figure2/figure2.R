# Rscript --vanilla figure2.R from any working directory.
args <- commandArgs(FALSE)
path <- grep("^--file=",args,value=TRUE)
if(length(path)) setwd(dirname(normalizePath(sub("^--file=","",path[1]))))
options(digits=16)
save_csv <- function(d,f) write.csv(d,f,row.names=FALSE,na='',fileEncoding="UTF-8")
x <- read.csv('inputs.csv',colClasses=c(id='character',series='character'),fileEncoding='UTF-8')
stopifnot(nrow(x)==88, !anyDuplicated(x$id), sum(x$include)==70,all(abs(x$r)<1),
          sum(!is.na(x$r_previous))==69,all(is.finite(x$year)), all(nzchar(x$doi)))

# Each series is a paper, survey and population in this snapshot.
group <- function(d,width) {
  k <- interaction(d$series,d$population,floor(d$year/width),drop=TRUE)
  y <- do.call(rbind,lapply(split(d,k),function(a){
    a <- a[order(a$id),]
    stopifnot(length(unique(a$article))==1L)
    data.frame(s1=a$s1[1],paper=a$paper[1],population=a$population[1],
      year=mean(a$year),corr=if(nrow(a)==1L) a$r else tanh(mean(atanh(a$r))),
      indirect=any(a$indirect),graphical=any(a$graphical),
      ids=paste(a$id,collapse='+'),n_input=nrow(a))
  }))
  y[order(y$year,y$paper),]
}

# The manuscript includes five social sibship estimates.
x$social <- x$s1 %in% c(12,35)
x$selected <- x$include==1
stopifnot(setequal(x$id[x$social],c("36","56","57","58","59")),
          sum(x$selected)==70,
          sum(!x$selected & x$s1 %in% c(17,27:34))==17,
          sum(!x$selected & x$s1==102)==1)

# Only selected rows enter the analysis. IDs link raw estimates to plotted points.
b <- 10L
pts <- group(x[x$selected, ], b)
members <- strsplit(pts$ids, "+", fixed=TRUE)
ids <- unlist(members)
stopifnot(length(ids)==70, !anyDuplicated(ids), setequal(ids,x$id[x$selected]))
idx <- rep(seq_len(nrow(pts)),lengths(members))[match(x$id,ids)]
selection <- x[,c("id","s1","article","population","cohort","year","r","reason",
                  "locator","doi","reference","indirect","graphical","social",
                  "change","year_previous","r_previous")]
selection$decision <- ifelse(!x$selected,"excluded",
                             ifelse(pts$n_input[idx]>1,"grouped","individual"))
selection$members <- pts$ids[idx]
selection$n_input <- pts$n_input[idx]
selection$plotted_year <- pts$year[idx]
selection$plotted_r <- pts$corr[idx]
selection <- selection[,c("id","s1","article","population","cohort","year","r",
                           "decision","members","n_input","plotted_year","plotted_r",
                           "reason","change","year_previous","r_previous",
                           "indirect","graphical","social","locator","doi","reference")]

rho <- cor(pts$year, pts$corr, method="spearman")
stopifnot(nrow(pts)==44, abs(rho-.662730876232033)<1e-12,
          length(unique(pts$paper))==16, sum(pts$n_input)==70,
          min(pts$corr)>0, max(pts$corr)<.30, sum(pts$s1 %in% c(12,35))==5)
stats <- data.frame(years=b,inputs=length(ids),points=nrow(pts),
                    studies=length(unique(pts$paper)),spearman=rho)
print(stats)
print(table(selection$decision))
save_csv(pts, "figure2.csv")
save_csv(selection, "selection.csv")
save_csv(stats, "results.csv")

library(ggplot2)
family <- "Liberation Sans"
# Descriptive logistic fit, constrained so the limiting
# correlation is at most one. Parameterization around 1900:
# f(t) = 1/(q + exp(a-k*(t-1900))), q = 1/L, x0 = 1900+(a-log(q))/k.
# q=0 is the exponential limit of the unconstrained model.
fitAt <- function(qmin) {
  obj <- function(par) {
    pred <- 1/(par[1]+exp(par[2]-par[3]*((pts$year-1900)/100)))
    sum((pts$corr-pred)^2)
  }
  starts <- list(c(2,2,1.3),c(4,1.6,3),c(1,2.1,.9),c(6,1,1))
  fits <- lapply(starts,function(v) nlminb(v,obj,lower=c(qmin,-Inf,0),
                          control=list(rel.tol=1e-10,iter.max=2000,eval.max=5000)))
  fits <- Filter(function(f)f$convergence==0,fits)
  stopifnot(length(fits)>1)
  fits[[which.min(sapply(fits,function(f)f$objective))]]
}
limit <- fitAt(0)
bounded <- fitAt(1)
par <- bounded$par
stopifnot(par[1]>=1)
pred <- data.frame(year=seq(min(pts$year),max(pts$year),length.out=501))
pred$corr <- 1/(par[1]+exp(par[2]-par[3]*((pred$year-1900)/100)))
cat(sprintf("%d years, free q %.6f, free SSE %.9f, bounded SSE %.9f, L %.5f, k %.8f, x0 %.4f\n",b,limit$par[1],limit$objective,bounded$objective,1/par[1],par[3]/100,1900+100*(par[2]-log(par[1]))/par[3]))
labels <- data.frame(
  id=c("1","22","21","11","48"),
  tx=c(1716,1759,1862,1820,1950),
  ty=c(.092,.136,.015,.212,.288),
  ex=c(1703,1771,1814,1848,1953),
  ey=c(.080,.124,.015,.206,.277),
  tag=c("Gagnon & Heyer (2001)\nQuébec, c. 1680",
        "Williams & Williams (1974)\nBritain, c. 1800",
        "Bocquet-Appel & Jakobi (1993)\nFrance, c. 1800",
        "Reher et al. (2008)\nSpain, c. 1892",
        "Murphy & Wang (2001)\nItaly, ages 40–44"))
labels <- rbind(labels,data.frame(id=c("24","27"),tx=c(1803,1908),ty=c(.157,.240),
  ex=c(1840,1907),ey=c(.149,.229),
  tag=c("Huestis & Maxwell (1932)\nOregon, c. 1882","Berent (1953)\nBritain, c. 1900")))
labels <- rbind(labels,data.frame(id="19",tx=1757,ty=.012,ex=1715,ey=.012,
  tag="Langford & Wilson (1985)\nEngland, c. 1700"))
labels <- cbind(labels,pts[match(labels$id,pts$ids),c("year","corr")])
stopifnot(!anyNA(labels))
pts$k <- factor(ifelse(pts$indirect,2,1),levels=1:2)
ink <- "#000000"

p <- ggplot(pts,aes(year,corr))+
  annotate("rect",xmin=1850,xmax=1910,ymin=-Inf,ymax=Inf,fill="#edf0f1")+
  annotate("text",x=1880,y=.283,label="Fertility\ntransition", family=family,
           size=4.5, lineheight=.98,fontface="italic",colour=ink)+
  annotate("text",x=1680,y=.288,label=sprintf("Spearman’s ρ = %.3f",rho),family=family,
           size=5.55,hjust=0,colour=ink)+
  geom_segment(data=labels,aes(xend=ex,yend=ey),linewidth=.32,colour="#879297")+
  geom_text(data=labels,aes(tx,ty,label=tag),size=3.95,lineheight=1.01,family=family,colour=ink)+
  geom_line(data=pred, aes(year,corr),colour="#238d80",linewidth=1.02)+
  geom_point(aes(shape=k,fill=k,size=k),colour="white",stroke=.42)+
  scale_shape_manual(values=c(21,24),labels=c("Cohort-based date","Estimated date"))+
  scale_fill_manual(values=c(ink,ink),labels=c("Cohort-based date","Estimated date"))+
  scale_size_manual(values=c(2.95,3.8),labels=c("Cohort-based date","Estimated date"))+
  scale_x_continuous(limits=c(1670,1995),breaks=seq(1700,1950,50),expand=c(0,0))+
  scale_y_continuous(limits=c(0,.301),breaks=seq(0,.3,.05),labels=function(x)sprintf("%.2f",x),expand=c(0,0))+
  labs(x="Approximate birth year of the offspring generation",y="Parent–offspring correlation in progeny size",shape=NULL,fill=NULL,size=NULL)+
  theme_classic(base_size=16,base_family=family)+
  theme(axis.title=element_text(size=16,colour=ink),axis.text=element_text(colour=ink),
        axis.title.x=element_text(margin=margin(t=10)),axis.title.y=element_text(margin=margin(r=10)),
        axis.line=element_line(linewidth=.44,colour=ink),legend.position="bottom",
        legend.text=element_text(size=13.5,colour=ink),legend.spacing.x=grid::unit(5,"pt"),
        plot.margin=margin(11,10,2,10))
stem <- "figure2"
ggsave(paste0(stem,".png"),p,width=9,height=9,dpi=300,bg="white",device=function(filename,width,height,...)png(filename,width=width,height=height,units="in",res=300,type="cairo",...))
ggsave(paste0(stem,".pdf"),p,width=9,height=9,device=cairo_pdf)
