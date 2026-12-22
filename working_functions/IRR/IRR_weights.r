##########################################################################################
#
##########################################################################################
identity.weights<-function(categ) {
  weights<-diag(length(categ))
  return (weights)
}
##########################################################################################
#
##########################################################################################
quadratic.weights<-function(categ) {
  q<-length(categ)
  weights<-diag(q)
  if (is.numeric(categ)) { 
    categ.vec<-sort(categ)
  }
  else {
    categ.vec<-1:length(categ)
  }
  xmin<-min(categ.vec)
  xmax<-max(categ.vec)
  for(k in 1:q){
    for(l in 1:q){
      weights[k,l]<-1-(categ.vec[k]-categ.vec[l])^2/(xmax-xmin)^2 
    }
  }
  return (weights)
}
##########################################################################################
#
##########################################################################################
linear.weights<-function(categ) {
  q<-length(categ)
  weights<-diag(q)
  if (is.numeric(categ)) { 
    categ.vec<-sort(categ)
  }
  else {
    categ.vec<-1:length(categ)
  }
  xmin<-min(categ.vec)
  xmax<-max(categ.vec)
  for(k in 1:q){
    for(l in 1:q){
      weights[k,l]<-1-abs(categ.vec[k]-categ.vec[l])/abs(xmax-xmin)
    }
  }
  return (weights)
}
##########################################################################################
#
##########################################################################################
radical.weights<-function(categ) {
  q<-length(categ)
  weights<-diag(q)
  if (is.numeric(categ)) { 
    categ.vec<-sort(categ)
  }
  else {
    categ.vec<-1:length(categ)
  }
  xmin<-min(categ.vec)
  xmax<-max(categ.vec)
  for(k in 1:q){
    for(l in 1:q){
      weights[k,l]<-1-sqrt(abs(categ.vec[k]-categ.vec[l]))/sqrt(abs(xmax-xmin))
    }
  }
  return (weights)
}
##########################################################################################
#
##########################################################################################
#' @title Generate ratio agreement weights
#' @description Generates the q x q matrix of ratio weights for the weighted agreement coefficients.
#' @param categ the categories of the rating scale: numbers are sorted and used as values, other categories are numbered 1 to q in the order given
#' @return q x q matrix of agreement weights, with 1 on the diagonal
#' @details With \eqn{x_k}{x_k} the value of category k, and \eqn{x_{min}}{x_min} and \eqn{x_{max}}{x_max} the smallest and largest values, \deqn{w_{kl} = 1 - \frac{((x_k - x_l) / (x_k + x_l))^2}{((x_{max} - x_{min}) / (x_{max} + x_{min}))^2}}{w_kl = 1 - ((x_k - x_l) / (x_k + x_l))^2 / ((x_max - x_min) / (x_max + x_min))^2}
#' The diagonal is 1, full agreement, also for a category of 0, where the formula gives 0/0.
#' @references Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @keywords reliability
#' @export
#' @examples
#' ratio.weights(categ = 0:3)
ratio.weights <- function(categ) {
  q <- length(categ)
  weights <- diag(q)
  if (is.numeric(categ)) {
    categ.vec <- sort(categ)
  } else {
    categ.vec <- 1:length(categ)
  }
  xmin <- min(categ.vec)
  xmax <- max(categ.vec)
  for (k in 1:q) {
    for (l in 1:q) {
      weights[k, l] <- 1 - ((categ.vec[k] - categ.vec[l]) / (categ.vec[k] + categ.vec[l]))^2 / ((xmax - xmin) / (xmax + xmin))^2
    }
  }
  # full agreement on the diagonal: the formula gives 0/0 there when a category is 0
  diag(weights) <- 1
  return(weights)
}
##########################################################################################
#
##########################################################################################
circular.weights<-function(categ) {
  q<-length(categ)
  weights<-diag(q)
  if (is.numeric(categ)) { 
    categ.vec<-sort(categ)
  }
  else {
    categ.vec<-1:length(categ)
  }
  xmin<-min(categ.vec)
  xmax<-max(categ.vec)
  U = xmax-xmin+1
  for(k in 1:q){
    for(l in 1:q){
      weights[k,l]<-(sin(pi*(categ.vec[k]-categ.vec[l])/U))^2
    }
  }
  weights<-1-weights/max(weights)
  return (weights)
}
##########################################################################################
#
##########################################################################################
bipolar.weights<-function(categ) {
  q<-length(categ)
  weights<-diag(q)
  if (is.numeric(categ)) { 
    categ.vec<-sort(categ)
  }
  else {
    categ.vec<-1:length(categ)
  }
  xmin<-min(categ.vec)
  xmax<-max(categ.vec)
  for(k in 1:q){
    for(l in 1:q){
      if (k!=l)
        weights[k,l]<-(categ.vec[k]-categ.vec[l])^2 / (((categ.vec[k]+categ.vec[l])-2*xmin)*(2*xmax-(categ.vec[k]+categ.vec[l])))
      else weights[k,l]<-0
    }
  }
  weights<-1-weights/max(weights)
  return (weights)
}
##########################################################################################
#
##########################################################################################
ordinal.weights<-function(categ) {
  q<-length(categ)
  weights<-diag(q)
  categ.vec<-1:length(categ)
  for(k in 1:q){
    for(l in 1:q){
      nkl<-max(k,l)-min(k,l)+1
      weights[k,l]<-nkl * (nkl-1)/2
    }
  }
  weights<-1-weights/max(weights)
  return (weights)
}
