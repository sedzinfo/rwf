#############################################################################################################################################################################################################
#HR
#############################################################################################################################################################################################################
#'TITLE
#'DESCRIPTION
#'@param
#'@keywordsHRV
#'@export
#'@examples
#'
HR<-function(mydata){
  hr<-c(0)
  n.beats<-length(mydata)
  hr[2:n.beats]<-60/diff(mydata)
  hr[1]<-hr[2]
  return(hr)
}
#############################################################################################################################################################################################################
#RR
#############################################################################################################################################################################################################
#'TITLE
#'DESCRIPTION
#'@param
#'@keywordsHRV
#'@export
#'@examples
#'
RR<-function(mydata){
  rr=c(0)
  n.beats<-length(mydata)
  rr[2:n.beats]<-1000*diff(mydata)
  rr[1]<-rr[2]
  return(rr)
}
#############################################################################################################################################################################################################
#
#############################################################################################################################################################################################################
#'TITLE
#'DESCRIPTION
#'@param
#'@keywordsHRV
#'@export
#'@examples
#'
build.hr.rr<-function(mydata){
  hr<-HR(mydata)
  rr<-RR(mydata)
  time<-mydata
  beat<-data.frame("heart.rate"=hr,"r.r.interval"=rr,"Time"=time)
  cat("Beats",nrow(beat))
  return(beat)
}
#############################################################################################################################################################################################################
#FILTER
#############################################################################################################################################################################################################
#'TITLE
#'DESCRIPTION
#'@param
#'@keywordsHRV
#'@export
#'@examples
#'
hrv.filter<-function(mydata,long=50,last=13,minbpm=25,maxbpm=200,mini=NULL,maxi=NULL,fixed=NULL){
  ulast=last
  umean=1.5*ulast
  hr=HR(mydata)
  beat=mydata
  rr=RR(mydata)
  index=2
  while(index<length(hr)){
    v=hr[max(index-long,1):index-1]
    M=sum(v)/length(v)
    if((100*abs((hr[index]-hr[index-1])/hr[index-1])<ulast|100*abs((hr[index]-hr[index+1])/hr[index+1])<ulast|100*abs((hr[index]-M)/M)<umean)&hr[index]>=minbpm&hr[index]<=maxbpm){
      index=index+1
      tmp=10+stats::sd(hr[max(index-long,1):index-1])
      if(tmp<12){tmp=12}
      if(tmp>20){tmp=20}
      ulast=tmp
      umean=1.5*tmp
    }
    else{
      hr=hr[-index]
      beat=beat[-index]
      rr=rr[-index]
    }
  }
  beat=data.frame(Time=beat,niHR=hr,RR=rr)
  cat("Beats",nrow(beat))
  return(beat$Time)
}
#############################################################################################################################################################################################################
#
#############################################################################################################################################################################################################
#'TITLE
#'DESCRIPTION
#'@param
#'@keywordsHRV
#'@export
#'@examples
#'
hrv.filter.data.frame<-function(mydata,long=50,last=13,minbpm=25,maxbpm=200,mini=NULL,maxi=NULL,fixed=NULL){
  ulast=last
  umean=1.5*ulast
  hr=mydata$heart.rate
  beat=mydata$Time
  rr=mydata$r.r.interval
  index=2
  while(index<length(hr)){
    v=hr[max(index-long,1):index-1]
    M=sum(v)/length(v)
    if((100*abs((hr[index]-hr[index-1])/hr[index-1])<ulast|100*abs((hr[index]-hr[index+1])/hr[index+1])<ulast|100*abs((hr[index]-M)/M)<umean)&hr[index]>=minbpm&hr[index]<=maxbpm){
      index=index+1
      tmp=10+stats::sd(hr[max(index-long,1):index-1])
      if(tmp<12){tmp=12}
      if(tmp>20){tmp=20}
      ulast=tmp
      umean=1.5*tmp
    }
    else{
      hr=hr[-index]
      beat=beat[-index]
      rr=rr[-index]
    }
  }
  beat=data.frame(Time=beat,niHR=hr,RR=rr)
  cat("Beats",nrow(beat))
  return(beat)
}
#############################################################################################################################################################################################################
#INTERPOLATE
#############################################################################################################################################################################################################
#'TITLE
#'DESCRIPTION
#'@param
#'@keywordsHRV
#'@export
#'@examples
#'
hrv.interpolate<-function(mydata,freqhr=4,method="linear"){
  first=head(mydata,1)
  last=tail(mydata,1)
  npoints=as.integer((last-first)*freqhr+1)
  cat("Numberofbeats:",length(HR(mydata)),"\nNumberofpoints:",npoints,"\n")
  if(method=="linear")
    fun=approxfun(mydata,HR(mydata),method="linear",ties="ordered")
  elsefun=splinefun(mydata,HR(mydata),method="monoH.FC",ties="ordered")
  vectorxint=seq(first,last,1/freqhr)
  interpolated.hr=fun(vectorxint)
  limit=30
  begindex=which(diff(mydata)>limit)
  beg=mydata[begindex]
  end=mydata[begindex+1]
  if(length(begindex)>0){for(i in 1:length(beg)){interpolated.hr[vectorxint>beg[i]&vectorxint<end[i]]=0;cat("Warning:intervalwithoutbeatsdetected\n")}}
  return(interpolated.hr)
}
#############################################################################################################################################################################################################
#FOURIER
#############################################################################################################################################################################################################
#' @title Compute frequency-domain heart rate variability
#' @description Computes the power of the heart rate variability spectrum in each frequency band, window by window, from an interpolated heart rate series.
#' @param interpolated.hr heart rate in beats per minute, sampled at \code{freqhr}, as from \code{hrv.interpolate()}
#' @param freqhr sampling frequency of \code{interpolated.hr} in Hz
#' @param size window length in seconds
#' @param shift shift between consecutive windows in seconds
#' @param sizesp number of points of each window after zero padding; the next power of 2 when \code{NULL}
#' @param scale not used
#' @param ULFmin lower limit of the ULF band in Hz
#' @param ULFmax upper limit of the ULF band in Hz
#' @param VLFmin lower limit of the VLF band in Hz
#' @param VLFmax upper limit of the VLF band in Hz
#' @param LFmin lower limit of the LF band in Hz
#' @param LFmax upper limit of the LF band in Hz
#' @param HFmin lower limit of the HF band in Hz
#' @param HFmax upper limit of the HF band in Hz
#' @param bandtolerance not used
#' @param relative not used
#' @return list of the power per window of the whole spectrum (\code{HRV}) and of each band (\code{ULF}, \code{VLF}, \code{LF}, \code{HF}), the ratio \code{LFHF}, and the \code{size}, \code{shift} and \code{sizesp} used
#' @details A band holds the frequencies \eqn{f} with \eqn{f_{min} \le f < f_{max}}{fmin <= f < fmax}.
#' The default bands are those of the RHRV package: ULF 0 to 0.03 Hz, VLF 0.03 to 0.05 Hz, LF 0.05 to 0.15 Hz and HF 0.15 to 0.4 Hz.
#' The Task Force (1996) bands differ: ULF up to 0.003 Hz, VLF 0.003 to 0.04 Hz and LF 0.04 to 0.15 Hz.
#' For them, set \code{ULFmax = 0.003}, \code{VLFmin = 0.003}, \code{VLFmax = 0.04} and \code{LFmin = 0.04}.
#' @references Task Force of the European Society of Cardiology and the North American Society of Pacing and Electrophysiology (1996). Heart rate variability: standards of measurement, physiological interpretation and clinical use. Circulation, 93(5), 1043-1065.
#' @keywords HRV
#' @export
#' @examples
#' hr <- 70 + 5 * sin(2 * pi * 0.1 * seq(0, 600, by = 0.25))
#' signal(interpolated.hr = hr, freqhr = 4, size = 100, shift = 10)
signal<-function(interpolated.hr,freqhr=4,size=100,shift=10,sizesp=NULL,scale="linear",ULFmin=0,ULFmax=0.03,VLFmin=0.03,VLFmax=0.05,LFmin=0.05,LFmax=0.15,HFmin=0.15,HFmax=0.4,bandtolerance=0.1,relative=FALSE){
  FreqAnalysis<-list()
  signal=1000/(interpolated.hr/60)
  signalLen=length(signal)
  shiftsamples=shift*freqhr
  sizesamples=floor(size*freqhr)
  if(is.null(sizesp)){sizesp=2^ceiling(log2(sizesamples))}
  if(sizesp<=sizesamples){lenZeroPadding=0}
  else{lenZeroPadding=sizesp-sizesamples}
  hamming=0.54-0.46*cos(2*pi*(0:(sizesamples-1))/(sizesamples-1))
  hammingfactor=1.586
  nw=1;begnw=1
  repeat{begnw=begnw+shiftsamples
  if((begnw+sizesamples-1)>=signalLen){break}
  nw=nw+1}
  cat("Windowingsignal",nw,"windows\n")
  freqs=seq(from=0,to=freqhr/2,length.out=(sizesamples+lenZeroPadding)/2)
  power<-function(spec_arg,freq_arg,fmin,fmax){
    band=spec_arg[freq_arg>=fmin&freq_arg<fmax]
    powerinband=hammingfactor*sum(band)/(2*length(spec_arg)^2)
    return(powerinband)
  }
  for(iin1:nw){
    beg=1+(shiftsamples*(i-1))
    window=signal[beg:(beg+sizesamples-1)]
    window=window-mean(window)
    window=window*hamming
    window=c(window,rep(0,len=lenZeroPadding))
    spec_tmp=Mod(fft(window))^2
    spec=spec_tmp[1:(length(spec_tmp)/2)]
    FreqAnalysis$HRV[i]=power(spec,freqs,0,0.5*freqhr)
    FreqAnalysis$ULF[i]=power(spec,freqs,ULFmin,ULFmax)
    FreqAnalysis$VLF[i]=power(spec,freqs,VLFmin,VLFmax)
    FreqAnalysis$LF[i]=power(spec,freqs,LFmin,LFmax)
    FreqAnalysis$HF[i]=power(spec,freqs,HFmin,HFmax)
    FreqAnalysis$LFHF[i]=FreqAnalysis$LF[i]/FreqAnalysis$HF[i]
  }
  FreqAnalysis$size=size
  FreqAnalysis$shift=shift
  FreqAnalysis$sizesp=sizesp
  return(FreqAnalysis)
}
#############################################################################################################################################################################################################
#TIMEDOMAIN
#############################################################################################################################################################################################################
#' @title Compute time-domain heart rate variability
#' @description Computes time-domain heart rate variability measures from beat times.
#' @param mydata beat times in seconds
#' @param size window length in seconds for SDANN and SDNNIDX
#' @param numofbins number of bins of the RR histogram; when \code{NULL}, the bins are \code{interval} wide
#' @param interval bin width of the RR histogram in milliseconds
#' @return data frame of \code{RRWindowMean}, \code{RRWindowSD}, the bin width (\code{bin_width_in_histogram_msec}), the window size (\code{window_size_sec}), the number of \code{windows}, \code{SDNN_msec}, \code{SDANN_msec}, \code{SDNNIDX_msec}, \code{pNN50_msec_percent}, \code{SDSD_msec}, \code{r-MSSD_msec}, \code{IRRR_msec}, \code{MADRR_msec}, \code{TINN_msec} and \code{HRV_index}
#' @details SDANN and SDNNIDX use windows of \code{size} seconds: 100 s by default, as in the RHRV package, not the 5-minute (300 s) segments of the Task Force (1996).
#' Set \code{size = 300} for those.
#' The RR histogram behind TINN and the HRV index has bins of \code{interval} ms: 7.8125 ms (1/128 s) by default, as the Task Force (1996) suggests.
#' @references Task Force of the European Society of Cardiology and the North American Society of Pacing and Electrophysiology (1996). Heart rate variability: standards of measurement, physiological interpretation and clinical use. Circulation, 93(5), 1043-1065.
#' @keywords HRV
#' @export
#' @examples
#' beats <- cumsum(rnorm(600, mean = 0.8, sd = 0.05))
#' time.domain(mydata = beats, size = 300)
time.domain<-function(mydata,size=100,numofbins=NULL,interval=7.8125){
  rr<-RR(mydata)
  hr<-HR(mydata)
  minRR=min(rr)
  maxRR=max(rr)
  if(!is.null(numofbins)){
    interval=(maxRR-minRR)/(numofbins-2)
    vecthist=seq(minRR-interval/2,maxRR+interval/2,len=numofbins)
  }else{
    medRR=(minRR+maxRR)/2
    lowhist=medRR-interval*ceiling((medRR-minRR)/interval)
    longhist=ceiling((maxRR-lowhist)/interval)+1
    vecthist=seq(from=lowhist,by=interval,length.out=longhist)
  }
  SDNN=stats::sd(rr,na.rm=TRUE)
  WindowMin=head(mydata,n=1)
  WindowMax=WindowMin+size
  Windowindex=1
  RRWindowMean=c(0)
  RRWindowSD=c(0)
  while(WindowMax<tail(mydata,1)){
    RRWindow=rr[mydata>=WindowMin&mydata<WindowMax]
    if(length(RRWindow)==0){
      RRWindowMean[Windowindex]=NA
      RRWindowSD[Windowindex]=NA
    }
    RRWindowMean[Windowindex]=mean(RRWindow)
    RRWindowSD[Windowindex]=stats::sd(RRWindow)
    WindowMin=WindowMin+size
    WindowMax=WindowMax+size
    Windowindex=Windowindex+1
  }
  numberOfWindows=Windowindex-1
  if(numberOfWindows<=1){print("Thereisnowindoworjustonewindow.Cannotcomputethestandarddeviation!!ReturningNAinSDANN\n")}
  SDANN=stats::sd(RRWindowMean)
  SDNNIDX=mean(RRWindowSD)
  NRRs=length(rr)
  RRDiffs=diff(rr)
  RRDiffs50=RRDiffs[abs(RRDiffs)>50]
  pNN50=100*length(RRDiffs50)/length(RRDiffs)
  SDSD=stats::sd(RRDiffs)
  rMSSD=sqrt(mean(RRDiffs^2))
  RRQuant=stats::quantile(RRDiffs)
  IRRR=RRQuant[[4]]-RRQuant[[2]]
  MADRR=stats::median(abs(RRDiffs))
  h=hist(rr,breaks=vecthist,plot=FALSE)
  area=length(rr)*interval
  maxhist=max(h$counts)
  TINN=area/maxhist
  HRVi=length(rr)/maxhist
  res<-data.frame("RRWindowMean"=RRWindowMean,"RRWindowSD"=RRWindowSD,"bin_width_in_histogram_msec"=interval,"window_size_sec"=size,"windows"=numberOfWindows,
                  "SDNN_msec"=SDNN,"SDANN_msec"=SDANN,"SDNNIDX_msec"=SDNNIDX,"pNN50_msec_percent"=pNN50,"SDSD_msec"=SDSD,"r-MSSD_msec"=rMSSD,"IRRR_msec"=IRRR,"MADRR_msec"=MADRR,"TINN_msec"=TINN,"HRV_index"=HRVi)
  return(res)
}
#############################################################################################################################################################################################################
#
#############################################################################################################################################################################################################
#' @title Compute time-domain heart rate variability from a data frame
#' @description Computes the time-domain heart rate variability measures of \code{time.domain()} from a data frame of RR intervals.
#' @param mydata data frame with the beat times in seconds in column \code{Time} and the RR intervals in milliseconds in column \code{r.r.interval}
#' @param size window length in seconds for SDANN and SDNNIDX
#' @param numofbins number of bins of the RR histogram; when \code{NULL}, the bins are \code{interval} wide
#' @param interval bin width of the RR histogram in milliseconds
#' @param verbose not used
#' @return data frame of \code{RRWindowMean}, \code{RRWindowSD}, the bin width (\code{bin_width_in_histogram_msec}), the window size (\code{window_size_sec}), the number of \code{windows}, \code{SDNN_msec}, \code{SDANN_msec}, \code{SDNNIDX_msec}, \code{pNN50_msec_percent}, \code{SDSD_msec}, \code{r-MSSD_msec}, \code{IRRR_msec}, \code{MADRR_msec}, \code{TINN_msec} and \code{HRV_index}
#' @details SDANN and SDNNIDX use windows of \code{size} seconds: 100 s by default, as in the RHRV package, not the 5-minute (300 s) segments of the Task Force (1996).
#' Set \code{size = 300} for those.
#' The RR histogram behind TINN and the HRV index has bins of \code{interval} ms: 1 ms by default, not the 7.8125 ms of \code{time.domain()} and the Task Force (1996).
#' So the TINN and HRV index of the two functions differ on the same beats (HRV index 54.55 against 10.54 in one test); set \code{interval = 7.8125} to match \code{time.domain()}.
#' @references Task Force of the European Society of Cardiology and the North American Society of Pacing and Electrophysiology (1996). Heart rate variability: standards of measurement, physiological interpretation and clinical use. Circulation, 93(5), 1043-1065.
#' @keywords HRV
#' @export
#' @examples
#' beats <- cumsum(rnorm(600, mean = 0.8, sd = 0.05))
#' rr <- data.frame(Time = beats[-1], r.r.interval = 1000 * diff(beats))
#' time.domain.data.frame(mydata = rr, size = 300, interval = 7.8125)
time.domain.data.frame<-function(mydata,size=100,numofbins=NULL,interval=1,verbose=NULL){
  minRR=min(mydata$r.r.interval)
  maxRR=max(mydata$r.r.interval)
  if(!is.null(numofbins)){
    interval=(maxRR-minRR)/(numofbins-2)
    vecthist=seq(minRR-interval/2,maxRR+interval/2,len=numofbins)
  }
  else{
    medRR=(minRR+maxRR)/2
    lowhist=medRR-interval*ceiling((medRR-minRR)/interval)
    longhist=ceiling((maxRR-lowhist)/interval)+1
    vecthist=seq(from=lowhist,by=interval,length.out=longhist)
  }
  SDNN=stats::sd(mydata$r.r.interval)
  WindowMin=head(mydata$Time,n=1)
  WindowMax=WindowMin+size
  Windowindex=1
  RRWindowMean=c(0)
  RRWindowSD=c(0)
  while(WindowMax<tail(mydata$Time,1)){
    RRWindow=mydata$r.r.interval[mydata$Time>=WindowMin&mydata$Time<WindowMax]
    if(length(RRWindow)==0){
      RRWindowMean[Windowindex]=NA
      RRWindowSD[Windowindex]=NA
    }
    RRWindowMean[Windowindex]=mean(RRWindow)
    RRWindowSD[Windowindex]=stats::sd(RRWindow)
    WindowMin=WindowMin+size
    WindowMax=WindowMax+size
    Windowindex=Windowindex+1
  }
  numberOfWindows=Windowindex-1
  SDANN=stats::sd(RRWindowMean)
  SDNNIDX=mean(RRWindowSD)
  NRRs=length(mydata$r.r.interval)
  RRDiffs=diff(mydata$r.r.interval)
  RRDiffs50=RRDiffs[abs(RRDiffs)>50]
  pNN50=100*length(RRDiffs50)/length(RRDiffs)
  SDSD=stats::sd(RRDiffs)
  rMSSD=sqrt(mean(RRDiffs^2))
  RRQuant=stats::quantile(RRDiffs)
  IRRR=RRQuant[[4]]-RRQuant[[2]]
  MADRR=stats::median(abs(RRDiffs))
  h=hist(mydata$r.r.interval,breaks=vecthist,plot=FALSE)
  area=length(mydata$r.r.interval)*interval
  maxhist=max(h$counts)
  TINN=area/maxhist
  HRVi=length(mydata$r.r.interval)/maxhist
  res<-data.frame("RRWindowMean"=RRWindowMean,"RRWindowSD"=RRWindowSD,"bin_width_in_histogram_msec"=interval,"window_size_sec"=size,"windows"=numberOfWindows,
                  "SDNN_msec"=SDNN,"SDANN_msec"=SDANN,"SDNNIDX_msec"=SDNNIDX,"pNN50_msec_percent"=pNN50,"SDSD_msec"=SDSD,"r-MSSD_msec"=rMSSD,"IRRR_msec"=IRRR,"MADRR_msec"=MADRR,"TINN_msec"=TINN,"HRV_index"=HRVi)
  return(res)
}