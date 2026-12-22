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
#' @title Interpolate the heart rate at a regular rate
#' @description Interpolates the instantaneous heart rate of the beats at \code{freqhr} points per second.
#' @param mydata beat times in seconds
#' @param freqhr sampling frequency of the result in Hz
#' @param method \code{"linear"} for linear interpolation; any other value uses monotone cubic splines (\code{stats::splinefun(method = "monoH.FC")})
#' @return numeric vector of the heart rate in beats per minute every 1 / \code{freqhr} seconds from the first to the last beat; 0 inside gaps of more than 30 seconds without beats
#' @importFrom stats approxfun splinefun
#' @importFrom utils head tail
#' @keywords HRV
#' @export
#' @examples
#' beats <- cumsum(rnorm(600, mean = 0.8, sd = 0.05))
#' hr <- hrv.interpolate(mydata = beats, freqhr = 4)
hrv.interpolate <- function(mydata, freqhr = 4, method = "linear") {
  first <- utils::head(mydata, 1)
  last <- utils::tail(mydata, 1)
  npoints <- as.integer((last - first) * freqhr + 1)
  cat("Number of beats:", length(HR(mydata = mydata)), "\nNumber of points:", npoints, "\n")
  if (method == "linear") {
    fun <- stats::approxfun(mydata, HR(mydata = mydata), method = "linear", ties = "ordered")
  } else {
    fun <- stats::splinefun(mydata, HR(mydata = mydata), method = "monoH.FC", ties = "ordered")
  }
  vectorxint <- seq(first, last, 1 / freqhr)
  interpolated_hr <- fun(vectorxint)
  limit <- 30
  begindex <- which(diff(mydata) > limit)
  beg <- mydata[begindex]
  end <- mydata[begindex + 1]
  if (length(begindex) > 0) {
    for (i in seq_along(beg)) {
      interpolated_hr[vectorxint > beg[i] & vectorxint < end[i]] <- 0
      cat("Warning: interval without beats detected\n")
    }
  }
  return(interpolated_hr)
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
#' @return list of the power (ms^2) per window of the whole spectrum (\code{HRV}) and of each band (\code{ULF}, \code{VLF}, \code{LF}, \code{HF}), the ratio \code{LFHF}, and the \code{size}, \code{shift} and \code{sizesp} used
#' @details The heart rate is turned into RR intervals in ms, \eqn{x_t = 60000 / hr_t}.
#' Each window is centered, multiplied by a Hamming window \eqn{w_t} and zero padded to \eqn{N} points.
#' The power of a band is the one-sided periodogram summed over the band:
#' \deqn{P = \frac{2 \sum_{f_{min} \le f_k < f_{max}} |X_k|^2}{N \sum_t w_t^2}}{P = 2 * sum(|X_k|^2 for fmin <= f_k < fmax) / (N * sum(w_t^2))}
#' where \eqn{X_k} is the discrete Fourier transform of the windowed series, so the power of the whole spectrum equals the variance of the window.
#' The default bands are those of the RHRV package: ULF 0 to 0.03 Hz, VLF 0.03 to 0.05 Hz, LF 0.05 to 0.15 Hz and HF 0.15 to 0.4 Hz.
#' The Task Force (1996) bands differ: ULF up to 0.003 Hz, VLF 0.003 to 0.04 Hz and LF 0.04 to 0.15 Hz.
#' For them, set \code{ULFmax = 0.003}, \code{VLFmin = 0.003}, \code{VLFmax = 0.04} and \code{LFmin = 0.04}.
#' @references Task Force of the European Society of Cardiology and the North American Society of Pacing and Electrophysiology (1996). Heart rate variability: standards of measurement, physiological interpretation and clinical use. Circulation, 93(5), 1043-1065.
#' @importFrom stats fft
#' @keywords HRV
#' @export
#' @examples
#' hr <- 70 + 5 * sin(2 * pi * 0.1 * seq(0, 600, by = 0.25))
#' signal(interpolated.hr = hr, freqhr = 4, size = 100, shift = 10)
signal <- function(interpolated.hr, freqhr = 4, size = 100, shift = 10, sizesp = NULL, scale = "linear", ULFmin = 0, ULFmax = 0.03, VLFmin = 0.03, VLFmax = 0.05, LFmin = 0.05, LFmax = 0.15, HFmin = 0.15, HFmax = 0.4, bandtolerance = 0.1, relative = FALSE) {
  freq_analysis <- list()
  # RR intervals in ms
  rr_signal <- 1000 / (interpolated.hr / 60)
  signal_length <- length(rr_signal)
  shift_samples <- shift * freqhr
  size_samples <- floor(size * freqhr)
  if (is.null(sizesp)) {
    sizesp <- 2^ceiling(log2(size_samples))
  }
  if (sizesp <= size_samples) {
    zero_padding <- 0
  } else {
    zero_padding <- sizesp - size_samples
  }
  n_fft <- size_samples + zero_padding
  hamming <- 0.54 - 0.46 * cos(2 * pi * (0:(size_samples - 1)) / (size_samples - 1))
  nw <- 1
  begnw <- 1
  repeat {
    begnw <- begnw + shift_samples
    if ((begnw + size_samples - 1) >= signal_length) {
      break
    }
    nw <- nw + 1
  }
  cat("Windowing signal:", nw, "windows\n")
  freqs <- seq(from = 0, to = freqhr / 2, length.out = n_fft / 2)
  # one-sided periodogram scaled by the FFT length and the energy of the window:
  # the power of the whole spectrum equals the variance of the window
  power <- function(spec_arg, freq_arg, fmin, fmax) {
    band <- spec_arg[freq_arg >= fmin & freq_arg < fmax]
    powerinband <- 2 * sum(band) / (n_fft * sum(hamming^2))
    return(powerinband)
  }
  for (i in 1:nw) {
    beg <- 1 + (shift_samples * (i - 1))
    window <- rr_signal[beg:(beg + size_samples - 1)]
    window <- window - mean(window)
    window <- window * hamming
    window <- c(window, rep(0, len = zero_padding))
    spec_tmp <- Mod(stats::fft(window))^2
    spec <- spec_tmp[1:(length(spec_tmp) / 2)]
    freq_analysis$HRV[i] <- power(spec, freqs, 0, 0.5 * freqhr)
    freq_analysis$ULF[i] <- power(spec, freqs, ULFmin, ULFmax)
    freq_analysis$VLF[i] <- power(spec, freqs, VLFmin, VLFmax)
    freq_analysis$LF[i] <- power(spec, freqs, LFmin, LFmax)
    freq_analysis$HF[i] <- power(spec, freqs, HFmin, HFmax)
    freq_analysis$LFHF[i] <- freq_analysis$LF[i] / freq_analysis$HF[i]
  }
  freq_analysis$size <- size
  freq_analysis$shift <- shift
  freq_analysis$sizesp <- sizesp
  return(freq_analysis)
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
#' @return data frame of \code{RRWindowMean}, \code{RRWindowSD}, the bin width (\code{bin_width_in_histogram_msec}), the window size (\code{window_size_sec}), the number of \code{windows}, \code{SDNN_msec}, \code{SDANN_msec}, \code{SDNNIDX_msec}, \code{pNN50_msec_percent}, \code{SDSD_msec}, \code{r.MSSD_msec}, \code{IRRR_msec}, \code{MADRR_msec}, \code{TINN_msec} and \code{HRV_index}
#' @details The RR intervals are \eqn{RR_i = 1000 (t_{i+1} - t_i)} ms between consecutive beats, and \eqn{\Delta RR_i = RR_{i+1} - RR_i}.
#' \deqn{SDNN = sd(RR), \quad rMSSD = \sqrt{\overline{\Delta RR^2}}, \quad pNN50 = 100 \frac{\#\{|\Delta RR_i| > 50\}}{n_{\Delta RR}}}{SDNN = sd(RR), rMSSD = sqrt(mean(dRR^2)), pNN50 = 100 * #(|dRR| > 50) / n(dRR)}
#' SDANN and SDNNIDX are the SD of the window means and the mean of the window SDs.
#' The windows are \code{size} seconds long: 100 s by default, as in the RHRV package, not the 5-minute (300 s) segments of the Task Force (1996).
#' Set \code{size = 300} for those.
#' The RR histogram behind TINN and the HRV index has bins of \code{interval} ms: 7.8125 ms (1/128 s) by default, as the Task Force (1996) suggests.
#' With \eqn{N} intervals, bin width \eqn{\Delta} and highest bin count \eqn{h_{max}}, TINN is the base of a triangle with the histogram's area and height:
#' \deqn{TINN = \frac{2 N \Delta}{h_{max}}, \quad HRV\ index = \frac{N}{h_{max}}}{TINN = 2 * N * interval / hmax, HRV index = N / hmax}
#' @references Task Force of the European Society of Cardiology and the North American Society of Pacing and Electrophysiology (1996). Heart rate variability: standards of measurement, physiological interpretation and clinical use. Circulation, 93(5), 1043-1065.
#' @importFrom stats sd quantile median
#' @importFrom utils head tail
#' @importFrom graphics hist
#' @keywords HRV
#' @export
#' @examples
#' beats <- cumsum(rnorm(600, mean = 0.8, sd = 0.05))
#' time.domain(mydata = beats, size = 300)
time.domain <- function(mydata, size = 100, numofbins = NULL, interval = 7.8125) {
  # RR intervals in ms, each at the time of the beat that ends it
  rr <- 1000 * diff(mydata)
  rr_time <- mydata[-1]
  hr <- HR(mydata = mydata)
  min_rr <- min(rr)
  max_rr <- max(rr)
  if (!is.null(numofbins)) {
    interval <- (max_rr - min_rr) / (numofbins - 2)
    vecthist <- seq(min_rr - interval / 2, max_rr + interval / 2, len = numofbins)
  } else {
    med_rr <- (min_rr + max_rr) / 2
    lowhist <- med_rr - interval * ceiling((med_rr - min_rr) / interval)
    longhist <- ceiling((max_rr - lowhist) / interval) + 1
    vecthist <- seq(from = lowhist, by = interval, length.out = longhist)
  }
  sdnn <- stats::sd(rr, na.rm = TRUE)
  window_min <- utils::head(mydata, n = 1)
  window_max <- window_min + size
  window_index <- 1
  rr_window_mean <- c(0)
  rr_window_sd <- c(0)
  while (window_max < utils::tail(mydata, 1)) {
    rr_window <- rr[rr_time >= window_min & rr_time < window_max]
    if (length(rr_window) == 0) {
      rr_window_mean[window_index] <- NA
      rr_window_sd[window_index] <- NA
    }
    rr_window_mean[window_index] <- mean(rr_window)
    rr_window_sd[window_index] <- stats::sd(rr_window)
    window_min <- window_min + size
    window_max <- window_max + size
    window_index <- window_index + 1
  }
  number_of_windows <- window_index - 1
  if (number_of_windows <= 1) {
    print("There is no window or just one window. Cannot compute the standard deviation! Returning NA in SDANN")
  }
  sdann <- stats::sd(rr_window_mean)
  sdnnidx <- mean(rr_window_sd)
  n_rrs <- length(rr)
  rr_diffs <- diff(rr)
  rr_diffs_50 <- rr_diffs[abs(rr_diffs) > 50]
  pnn50 <- 100 * length(rr_diffs_50) / length(rr_diffs)
  sdsd <- stats::sd(rr_diffs)
  rmssd <- sqrt(mean(rr_diffs^2))
  rr_quant <- stats::quantile(rr_diffs)
  irrr <- rr_quant[[4]] - rr_quant[[2]]
  madrr <- stats::median(abs(rr_diffs))
  h <- graphics::hist(rr, breaks = vecthist, plot = FALSE)
  area <- length(rr) * interval
  maxhist <- max(h$counts)
  # base of a triangle with the area and height of the histogram
  tinn <- 2 * area / maxhist
  hrvi <- length(rr) / maxhist
  result <- data.frame(
    "RRWindowMean" = rr_window_mean, "RRWindowSD" = rr_window_sd, "bin_width_in_histogram_msec" = interval, "window_size_sec" = size, "windows" = number_of_windows,
    "SDNN_msec" = sdnn, "SDANN_msec" = sdann, "SDNNIDX_msec" = sdnnidx, "pNN50_msec_percent" = pnn50, "SDSD_msec" = sdsd, "r-MSSD_msec" = rmssd, "IRRR_msec" = irrr, "MADRR_msec" = madrr, "TINN_msec" = tinn, "HRV_index" = hrvi
  )
  return(result)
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
#' @return data frame of \code{RRWindowMean}, \code{RRWindowSD}, the bin width (\code{bin_width_in_histogram_msec}), the window size (\code{window_size_sec}), the number of \code{windows}, \code{SDNN_msec}, \code{SDANN_msec}, \code{SDNNIDX_msec}, \code{pNN50_msec_percent}, \code{SDSD_msec}, \code{r.MSSD_msec}, \code{IRRR_msec}, \code{MADRR_msec}, \code{TINN_msec} and \code{HRV_index}
#' @details The measures and their formulas are those of \code{time.domain()}.
#' SDANN and SDNNIDX use windows of \code{size} seconds: 100 s by default, as in the RHRV package, not the 5-minute (300 s) segments of the Task Force (1996).
#' Set \code{size = 300} for those.
#' The RR histogram behind TINN and the HRV index has bins of \code{interval} ms: 1 ms by default, not the 7.8125 ms of \code{time.domain()} and the Task Force (1996).
#' So the TINN and HRV index of the two functions differ on the same beats (HRV index 54.55 against 10.54 in one test); set \code{interval = 7.8125} to match \code{time.domain()}.
#' With \eqn{N} intervals, bin width \eqn{\Delta} and highest bin count \eqn{h_{max}}:
#' \deqn{TINN = \frac{2 N \Delta}{h_{max}}, \quad HRV\ index = \frac{N}{h_{max}}}{TINN = 2 * N * interval / hmax, HRV index = N / hmax}
#' @references Task Force of the European Society of Cardiology and the North American Society of Pacing and Electrophysiology (1996). Heart rate variability: standards of measurement, physiological interpretation and clinical use. Circulation, 93(5), 1043-1065.
#' @importFrom stats sd quantile median
#' @importFrom utils head tail
#' @importFrom graphics hist
#' @keywords HRV
#' @export
#' @examples
#' beats <- cumsum(rnorm(600, mean = 0.8, sd = 0.05))
#' rr <- data.frame(Time = beats[-1], r.r.interval = 1000 * diff(beats))
#' time.domain.data.frame(mydata = rr, size = 300, interval = 7.8125)
time.domain.data.frame <- function(mydata, size = 100, numofbins = NULL, interval = 1, verbose = NULL) {
  min_rr <- min(mydata$r.r.interval)
  max_rr <- max(mydata$r.r.interval)
  if (!is.null(numofbins)) {
    interval <- (max_rr - min_rr) / (numofbins - 2)
    vecthist <- seq(min_rr - interval / 2, max_rr + interval / 2, len = numofbins)
  } else {
    med_rr <- (min_rr + max_rr) / 2
    lowhist <- med_rr - interval * ceiling((med_rr - min_rr) / interval)
    longhist <- ceiling((max_rr - lowhist) / interval) + 1
    vecthist <- seq(from = lowhist, by = interval, length.out = longhist)
  }
  sdnn <- stats::sd(mydata$r.r.interval)
  window_min <- utils::head(mydata$Time, n = 1)
  window_max <- window_min + size
  window_index <- 1
  rr_window_mean <- c(0)
  rr_window_sd <- c(0)
  while (window_max < utils::tail(mydata$Time, 1)) {
    rr_window <- mydata$r.r.interval[mydata$Time >= window_min & mydata$Time < window_max]
    if (length(rr_window) == 0) {
      rr_window_mean[window_index] <- NA
      rr_window_sd[window_index] <- NA
    }
    rr_window_mean[window_index] <- mean(rr_window)
    rr_window_sd[window_index] <- stats::sd(rr_window)
    window_min <- window_min + size
    window_max <- window_max + size
    window_index <- window_index + 1
  }
  number_of_windows <- window_index - 1
  sdann <- stats::sd(rr_window_mean)
  sdnnidx <- mean(rr_window_sd)
  n_rrs <- length(mydata$r.r.interval)
  rr_diffs <- diff(mydata$r.r.interval)
  rr_diffs_50 <- rr_diffs[abs(rr_diffs) > 50]
  pnn50 <- 100 * length(rr_diffs_50) / length(rr_diffs)
  sdsd <- stats::sd(rr_diffs)
  rmssd <- sqrt(mean(rr_diffs^2))
  rr_quant <- stats::quantile(rr_diffs)
  irrr <- rr_quant[[4]] - rr_quant[[2]]
  madrr <- stats::median(abs(rr_diffs))
  h <- graphics::hist(mydata$r.r.interval, breaks = vecthist, plot = FALSE)
  area <- length(mydata$r.r.interval) * interval
  maxhist <- max(h$counts)
  # base of a triangle with the area and height of the histogram
  tinn <- 2 * area / maxhist
  hrvi <- length(mydata$r.r.interval) / maxhist
  result <- data.frame(
    "RRWindowMean" = rr_window_mean, "RRWindowSD" = rr_window_sd, "bin_width_in_histogram_msec" = interval, "window_size_sec" = size, "windows" = number_of_windows,
    "SDNN_msec" = sdnn, "SDANN_msec" = sdann, "SDNNIDX_msec" = sdnnidx, "pNN50_msec_percent" = pnn50, "SDSD_msec" = sdsd, "r-MSSD_msec" = rmssd, "IRRR_msec" = irrr, "MADRR_msec" = madrr, "TINN_msec" = tinn, "HRV_index" = hrvi
  )
  return(result)
}