##########################################################################################
#
##########################################################################################
#AGREE.COEFF3.DIST.R (September 26, 2015)
#Description: This script file contains a series of R functions for computing various agreement coefficients for multiple raters (2 or more)
#when the input data file is in the form of nxq matrix or data frame showing the count of raters by subject and by category.
#That is n=number of subjects, and q=number of categories. A typical table entry (i,k) represents the number of raters who classified subject i into category k. 
#Author: Kilem L. Gwet, Ph.D. (Please send comments to: gwet@agreestat.com. Thank you)
#===========================================================================================
#gwet.ac1.dist: Gwet's AC1/Ac2 coefficient (Gwet(2008)) and its standard error for multiple raters
#when input dataset is a nxq matrix representing the distribution of raters by subject and by category. 
#-------------
#The input data "ratings" is an nxq matrix showing the number of raters by subject and category.
#A typical entry associated with a subject and a category represents the number of raters who classified the subject into the specified category.
#Exclude all subjects that are not rated by any rater.
#Gwet, K. L. (2008). "Computing inter-rater reliability and its variance in the presence of high agreement." British Journal of Mathematical and Statistical Psychology, 61, 29-48.
#===========================================================================================
#' @title Compute Gwet's AC1 for several raters from rating counts
#' @description Computes Gwet's AC1, or AC2 when weights are given, with its standard error, confidence interval and p value, for several raters from the number of raters per subject and category.
#' @param ratings n x q matrix: the number of raters who put each subject (row) in each category (column); subjects rated by no rater must be removed
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights; named weights take the categories as 1 to q, in the order of the columns of \code{ratings}
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{r_{ik}}{r_ik} the number of raters who put subject i in category k, \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' \eqn{\pi_k = \frac{1}{n} \sum_i r_{ik} / r_i}{pi_k = mean_i(r_ik / r_i)} is the mean proportion of raters who put a subject in category k.
#' With \eqn{T_w = \sum_k \sum_l w_{kl}}{Tw = sum of the weights}: \deqn{p_e = \frac{T_w}{q(q-1)} \sum_k \pi_k (1 - \pi_k)}{pe = Tw / (q (q - 1)) * sum(pi_k (1 - pi_k))}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' @references Gwet, K. L. (2008). Computing inter-rater reliability and its variance in the presence of high agreement. British Journal of Mathematical and Statistical Psychology, 61(1), 29-48.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @importFrom utils write.table
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(3, 0, 0, 2, 1, 0, 0, 3, 0, 1, 1, 1, 0, 0, 3), ncol = 3, byrow = TRUE)
#' gwet.ac1.dist(ratings = ratings)
#' gwet.ac1.dist(ratings = ratings, weights = quadratic.weights(categ = 1:3))
gwet.ac1.dist <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE) {
  agree.mat <- as.matrix(ratings)
  n <- nrow(agree.mat) # number of subjects
  q <- ncol(agree.mat) # number of categories
  f <- n / N # final population correction
  # creating the weights matrix
  # named weights take the categories as 1..q, in the order of the columns of ratings
  if (is.character(weights)) {
    weights.mat <- switch(weights,
      quadratic = quadratic.weights(categ = 1:q),
      ordinal = ordinal.weights(categ = 1:q),
      linear = linear.weights(categ = 1:q),
      radical = radical.weights(categ = 1:q),
      ratio = ratio.weights(categ = 1:q),
      circular = circular.weights(categ = 1:q),
      bipolar = bipolar.weights(categ = 1:q),
      identity.weights(categ = 1:q)
    )
  } else {
    weights.mat <- as.matrix(weights)
  }
  agree.mat.w <- t(weights.mat %*% t(agree.mat))
  # calculating gwet's ac1 coefficient
  ri.vec <- agree.mat %*% rep(1, q)
  sum.q <- (agree.mat * (agree.mat.w - 1)) %*% rep(1, q)
  n2more <- sum(ri.vec >= 2)
  pa <- sum(sum.q[ri.vec >= 2] / ((ri.vec * (ri.vec - 1))[ri.vec >= 2])) / n2more
  pi.vec <- t(t(rep(1 / n, n)) %*% (agree.mat / (ri.vec %*% t(rep(1, q)))))
  pe <- sum(weights.mat) * sum(pi.vec * (1 - pi.vec)) / (q * (q - 1))
  gwet.ac1 <- (pa - pe) / (1 - pe)
  # calculating variance, stderr & p-value of gwet's ac1 coefficient
  den.ivec <- ri.vec * (ri.vec - 1)
  den.ivec <- den.ivec - (den.ivec == 0) # this operation replaces each 0 value with -1 to make the next ratio calculation always possible.
  pa.ivec <- sum.q / den.ivec
  pe.r2 <- pe * (ri.vec >= 2)
  ac1.ivec <- (n / n2more) * (pa.ivec - pe.r2) / (1 - pe)
  pe.ivec <- (sum(weights.mat) / (q * (q - 1))) * (agree.mat %*% (1 - pi.vec)) / ri.vec
  ac1.ivec.x <- ac1.ivec - 2 * (1 - gwet.ac1) * (pe.ivec - pe) / (1 - pe)
  var.ac1 <- ((1 - f) / (n * (n - 1))) * sum((ac1.ivec.x - gwet.ac1)^2)
  stderr <- sqrt(var.ac1) # ac1's standard error
  p.value <- 2 * (1 - stats::pt(abs(gwet.ac1 / stderr), n - 1))
  lcb <- gwet.ac1 - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, gwet.ac1 + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights.mat) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("Gwet's AC2 Coefficient\n")
      cat("==========================\n")
      cat("AC2 coefficient:", gwet.ac1, "\n")
      cat("Standard error:", stderr, "\n")
      cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
      cat("P-value: ", p.value, "\n")
      cat(proportion, "agreement:", pa, "\n")
      cat(proportion, "chance agreement:", pe, "\n")
      cat("Weights:\n")
      cat("********\n")
      utils::write.table(weights.mat, row.names = FALSE, col.names = FALSE)
      cat("\n")
    } else {
      cat("Gwet's AC1 Coefficient\n")
      cat("==========================\n")
      cat("AC1 coefficient:", gwet.ac1, "\n")
      cat("Standard error:", stderr, "\n")
      cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
      cat("P-value: ", p.value, "\n")
    }
  }
  return(invisible(c(pa, pe, gwet.ac1, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#=====================================================================================
#fleiss.kappa.dist: This function computes Fleiss' generalized kappa coefficient (see Fleiss(1971)) and its standard error for 3 raters or more 
#when input dataset is a nxq matrix representing the distribution of raters by subject and by category. 
#-------------
#The input data "ratings" is an nxq matrix showing the number of raters by subject and category. A typical entry associated with a subject and a category, 
#represents the number of raters who classified the subject into the specified category. Exclude all subjects that are not rated by any rater.
#Fleiss, J. L. (1981). Statistical Methods for Rates and Proportions. John Wiley & Sons.
#======================================================================================
#' @title Compute Fleiss' kappa for several raters from rating counts
#' @description Computes Fleiss' generalized kappa with its standard error, confidence interval and p value, for several raters from the number of raters per subject and category.
#' @param ratings n x q matrix: the number of raters who put each subject (row) in each category (column); subjects rated by no rater must be removed
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights; named weights take the categories as 1 to q, in the order of the columns of \code{ratings}
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{r_{ik}}{r_ik} the number of raters who put subject i in category k, \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' \eqn{\pi_k = \frac{1}{n} \sum_i r_{ik} / r_i}{pi_k = mean_i(r_ik / r_i)} is the mean proportion of raters who put a subject in category k.
#' \deqn{p_e = \sum_k \sum_l w_{kl} \pi_k \pi_l}{pe = sum(w_kl pi_k pi_l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' @references Fleiss, J. L. (1971). Measuring nominal scale agreement among many raters. Psychological Bulletin, 76(5), 378-382.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @importFrom utils write.table
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(3, 0, 0, 2, 1, 0, 0, 3, 0, 1, 1, 1, 0, 0, 3), ncol = 3, byrow = TRUE)
#' fleiss.kappa.dist(ratings = ratings)
#' fleiss.kappa.dist(ratings = ratings, weights = quadratic.weights(categ = 1:3))
fleiss.kappa.dist <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE) {
  agree.mat <- as.matrix(ratings)
  n <- nrow(agree.mat) # number of subjects
  q <- ncol(agree.mat) # number of categories
  f <- n / N # final population correction
  # creating the weights matrix
  # named weights take the categories as 1..q, in the order of the columns of ratings
  if (is.character(weights)) {
    weights.mat <- switch(weights,
      quadratic = quadratic.weights(categ = 1:q),
      ordinal = ordinal.weights(categ = 1:q),
      linear = linear.weights(categ = 1:q),
      radical = radical.weights(categ = 1:q),
      ratio = ratio.weights(categ = 1:q),
      circular = circular.weights(categ = 1:q),
      bipolar = bipolar.weights(categ = 1:q),
      identity.weights(categ = 1:q)
    )
  } else {
    weights.mat <- as.matrix(weights)
  }
  agree.mat.w <- t(weights.mat %*% t(agree.mat))
  # calculating fleiss's generalized kappa coefficient
  ri.vec <- agree.mat %*% rep(1, q)
  sum.q <- (agree.mat * (agree.mat.w - 1)) %*% rep(1, q)
  n2more <- sum(ri.vec >= 2)
  pa <- sum(sum.q[ri.vec >= 2] / ((ri.vec * (ri.vec - 1))[ri.vec >= 2])) / n2more
  pi.vec <- t(t(rep(1 / n, n)) %*% (agree.mat / (ri.vec %*% t(rep(1, q)))))
  pe <- sum(weights.mat * (pi.vec %*% t(pi.vec)))
  fleiss.kappa <- (pa - pe) / (1 - pe)
  # calculating variance, stderr & p-value of Fleiss' kappa coefficient
  den.ivec <- ri.vec * (ri.vec - 1)
  den.ivec <- den.ivec - (den.ivec == 0) # this operation replaces each 0 value with -1 to make the next ratio calculation always possible.
  pa.ivec <- sum.q / den.ivec
  pe.r2 <- pe * (ri.vec >= 2)
  kappa.ivec <- (n / n2more) * (pa.ivec - pe.r2) / (1 - pe)
  pi.vec.wk. <- weights.mat %*% pi.vec
  pi.vec.w.k <- t(weights.mat) %*% pi.vec
  pi.vec.w <- (pi.vec.wk. + pi.vec.w.k) / 2
  pe.ivec <- (agree.mat %*% pi.vec.w) / ri.vec
  kappa.ivec.x <- kappa.ivec - 2 * (1 - fleiss.kappa) * (pe.ivec - pe) / (1 - pe)
  var.fleiss <- ((1 - f) / (n * (n - 1))) * sum((kappa.ivec.x - fleiss.kappa)^2)
  stderr <- sqrt(var.fleiss) # kappa's standard error
  p.value <- 2 * (1 - stats::pt(abs(fleiss.kappa / stderr), n - 1))
  lcb <- fleiss.kappa - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, fleiss.kappa + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights.mat) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Fleiss' Kappa Coefficient\n")
    cat("==========================\n")
    cat("Fleiss Kappa Coefficient:", fleiss.kappa, "\n")
    cat("Standard Error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("Weights:\n")
      cat("********\n")
      utils::write.table(weights.mat, row.names = FALSE, col.names = FALSE)
      cat("\n")
    }
  }
  return(invisible(c(pa, pe, fleiss.kappa, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#=====================================================================================
#krippen.alpha.dist: This function computes Krippendorff's alpha coefficient (see Krippendorff(1970, 1980)) and its standard error for 3 raters or more 
#when input dataset is a nxq matrix representing the distribution of raters by subject and by category. 
#The input data "ratings" is an nxq matrix showing the number of raters by subject and category. A typical entry associated
#with a subject and a category, represents the number of raters who classified the subject into the specified category. Exclude all subjects that are not rated by any rater.
#-------------
#The algorithm used to compute krippendorff's alpha is very different from anything that was published on this topic. 
#Instead, it follows the equations presented by K. Gwet (2014), which are much simpler and produce the exact same results.
#Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#Krippendorff (1970). "Bivariate agreement coefficients for reliability of data." Sociological Methodology,2,139-150
#Krippendorff (1980). Content analysis: An introduction to its methodology (2nd ed.), New-bury Park, CA: Sage.
#======================================================================================
#' @title Compute Krippendorff's alpha for several raters from rating counts
#' @description Computes Krippendorff's alpha with its standard error, confidence interval and p value, for several raters from the number of raters per subject and category.
#' @param ratings n x q matrix: the number of raters who put each subject (row) in each category (column); subjects rated by no rater must be removed
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights; named weights take the categories as 1 to q, in the order of the columns of \code{ratings}
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details Here \eqn{r_{ik}}{r_ik} is the number of raters who put subject i in category k, \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more.
#' Krippendorff's alpha adjusts the agreement of the subjects rated by two raters or more, with \eqn{\bar{r}}{rbar} their mean number of raters and \eqn{\epsilon = 1 / \sum_i r_i}{epsilon = 1 / sum(r_i)}: \deqn{p_a = (1 - \epsilon) \frac{1}{n} \sum_i \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{\bar{r} (r_i - 1)} + \epsilon}{pa = (1 - epsilon) * mean_i sum_k r_ik (r*_ik - 1) / (rbar (r_i - 1)) + epsilon}with \eqn{\pi_k = \frac{1}{n} \sum_i r_{ik} / \bar{r}}{pi_k = mean_i(r_ik) / rbar} in \deqn{p_e = \sum_k \sum_l w_{kl} \pi_k \pi_l}{pe = sum(w_kl pi_k pi_l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' @references Krippendorff, K. (1970). Estimating the reliability, systematic error, and random error of interval data. Educational and Psychological Measurement, 30(1), 61-70.
#' Krippendorff, K. (1980). Content analysis: An introduction to its methodology. Sage.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @importFrom utils write.table
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(3, 0, 0, 2, 1, 0, 0, 3, 0, 1, 1, 1, 0, 0, 3), ncol = 3, byrow = TRUE)
#' krippen.alpha.dist(ratings = ratings)
#' krippen.alpha.dist(ratings = ratings, weights = quadratic.weights(categ = 1:3))
krippen.alpha.dist <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE) {
  agree.mat <- as.matrix(ratings)
  n.tot <- nrow(agree.mat) # number of subjects
  q <- ncol(agree.mat) # number of categories
  f <- n.tot / N # final population correction
  # creating the weights matrix
  # named weights take the categories as 1..q, in the order of the columns of ratings
  if (is.character(weights)) {
    weights.mat <- switch(weights,
      quadratic = quadratic.weights(categ = 1:q),
      ordinal = ordinal.weights(categ = 1:q),
      linear = linear.weights(categ = 1:q),
      radical = radical.weights(categ = 1:q),
      ratio = ratio.weights(categ = 1:q),
      circular = circular.weights(categ = 1:q),
      bipolar = bipolar.weights(categ = 1:q),
      identity.weights(categ = 1:q)
    )
  } else {
    weights.mat <- as.matrix(weights)
  }
  agree.mat.w <- t(weights.mat %*% t(agree.mat))
  # calculating krippendorff's alpha coefficient
  ri.vec <- agree.mat %*% rep(1, q)
  agree.mat <- agree.mat[(ri.vec >= 2), ]
  agree.mat.w <- agree.mat.w[(ri.vec >= 2), ]
  ri.vec <- ri.vec[(ri.vec >= 2)]
  ri.mean <- mean(ri.vec)
  n <- nrow(agree.mat)
  epsi <- 1 / sum(ri.vec)
  sum.q <- (agree.mat * (agree.mat.w - 1)) %*% rep(1, q)
  pa <- (1 - epsi) * sum(sum.q / (ri.mean * (ri.vec - 1))) / n + epsi
  pi.vec <- t(t(rep(1 / n, n)) %*% (agree.mat / ri.mean))
  pe <- sum(weights.mat * (pi.vec %*% t(pi.vec)))
  krippen.alpha <- (pa - pe) / (1 - pe)
  # calculating variance, stderr & p-value of Krippendorff's alpha coefficient
  den.ivec <- ri.mean * (ri.vec - 1)
  pa.ivec <- sum.q / den.ivec
  pa.v <- mean(pa.ivec)
  pa.ivec <- (pa.ivec - pa.v * (ri.vec - ri.mean) / ri.mean)
  krippen.ivec <- (pa.ivec - pe) / (1 - pe)
  pi.vec.wk. <- weights.mat %*% pi.vec
  pi.vec.w.k <- t(weights.mat) %*% pi.vec
  pi.vec.w <- (pi.vec.wk. + pi.vec.w.k) / 2
  pe.ivec <- (agree.mat %*% pi.vec.w) / ri.mean - pe * (ri.vec - ri.mean) / ri.mean
  kalpha <- (pa.v - pe) / (1 - pe)
  krippen.ivec.x <- krippen.ivec - 2 * (1 - kalpha) * (pe.ivec - pe) / (1 - pe)
  var.krippen <- ((1 - f) / (n * (n - 1))) * sum((krippen.ivec.x - kalpha)^2)
  stderr <- sqrt(var.krippen) # alpha's standard error
  p.value <- 2 * (1 - stats::pt(abs(krippen.alpha / stderr), n.tot - 1))
  lcb <- krippen.alpha - stderr * stats::qt(1 - (1 - conflev) / 2, n.tot - 1) # lower confidence bound
  ucb <- min(1, krippen.alpha + stderr * stats::qt(1 - (1 - conflev) / 2, n.tot - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights.mat) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Krippendorff's Alpha Coefficient\n")
    cat("================================\n")
    cat("Krippendorff Alpha Coefficient:", krippen.alpha, "\n")
    cat("Standard Error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("Weights:\n")
      cat("********\n")
      utils::write.table(weights.mat, row.names = FALSE, col.names = FALSE)
      cat("\n")
    }
  }
  return(invisible(c(pa, pe, krippen.alpha, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#===========================================================================================
#bp.coeff.dist: Brennan-Prediger coefficient (see Brennan & Prediger(1981)) and its standard error for multiple raters when input 
#dataset is a nxq matrix representing the distribution of raters by subject and by category.
#The input data "ratings" is an nxq matrix showing the number of raters by subject and category. A typical entry associated
#with a subject and a category, represents the number of raters who classified the subject into the specified category. Exclude all subjects that are not rated by any rater.
#--------------------------------------------
#Brennan, R.L., and Prediger, D. J. (1981). ``Coefficient Kappa: some uses, misuses, and alternatives." Educational and Psychological Measurement, 41, 687-699.
#======================================================================================
#' @title Compute the Brennan-Prediger coefficient for several raters from rating counts
#' @description Computes the Brennan-Prediger coefficient with its standard error, confidence interval and p value, for several raters from the number of raters per subject and category.
#' @param ratings n x q matrix: the number of raters who put each subject (row) in each category (column); subjects rated by no rater must be removed
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights; named weights take the categories as 1 to q, in the order of the columns of \code{ratings}
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{r_{ik}}{r_ik} the number of raters who put subject i in category k, \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' With \eqn{T_w = \sum_k \sum_l w_{kl}}{Tw = sum of the weights}: \deqn{p_e = \frac{T_w}{q^2}}{pe = Tw / q^2}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' @references Brennan, R. L., & Prediger, D. J. (1981). Coefficient kappa: Some uses, misuses, and alternatives. Educational and Psychological Measurement, 41(3), 687-699.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @importFrom utils write.table
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(3, 0, 0, 2, 1, 0, 0, 3, 0, 1, 1, 1, 0, 0, 3), ncol = 3, byrow = TRUE)
#' bp.coeff.dist(ratings = ratings)
#' bp.coeff.dist(ratings = ratings, weights = quadratic.weights(categ = 1:3))
bp.coeff.dist <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE) {
  agree.mat <- as.matrix(ratings)
  n <- nrow(agree.mat) # number of subjects
  q <- ncol(agree.mat) # number of categories
  f <- n / N # final population correction
  # creating the weights matrix
  # named weights take the categories as 1..q, in the order of the columns of ratings
  if (is.character(weights)) {
    weights.mat <- switch(weights,
      quadratic = quadratic.weights(categ = 1:q),
      ordinal = ordinal.weights(categ = 1:q),
      linear = linear.weights(categ = 1:q),
      radical = radical.weights(categ = 1:q),
      ratio = ratio.weights(categ = 1:q),
      circular = circular.weights(categ = 1:q),
      bipolar = bipolar.weights(categ = 1:q),
      identity.weights(categ = 1:q)
    )
  } else {
    weights.mat <- as.matrix(weights)
  }
  agree.mat.w <- t(weights.mat %*% t(agree.mat))
  # calculating Brennan-Prediger coefficient
  ri.vec <- agree.mat %*% rep(1, q)
  sum.q <- (agree.mat * (agree.mat.w - 1)) %*% rep(1, q)
  n2more <- sum(ri.vec >= 2)
  pa <- sum(sum.q[ri.vec >= 2] / ((ri.vec * (ri.vec - 1))[ri.vec >= 2])) / n2more
  pi.vec <- t(t(rep(1 / n, n)) %*% (agree.mat / (ri.vec %*% t(rep(1, q)))))
  pe <- sum(weights.mat) / (q^2)
  bp.coeff <- (pa - pe) / (1 - pe)
  # calculating variance, stderr & p-value of Brennan-Prediger coefficient
  den.ivec <- ri.vec * (ri.vec - 1)
  den.ivec <- den.ivec - (den.ivec == 0) # this operation replaces each 0 value with -1 to make the next ratio calculation always possible.
  pa.ivec <- sum.q / den.ivec
  pe.r2 <- pe * (ri.vec >= 2)
  bp.ivec <- (n / n2more) * (pa.ivec - pe.r2) / (1 - pe)
  var.bp <- ((1 - f) / (n * (n - 1))) * sum((bp.ivec - bp.coeff)^2)
  stderr <- sqrt(var.bp) # BP's standard error
  p.value <- 2 * (1 - stats::pt(abs(bp.coeff / stderr), n - 1))
  lcb <- bp.coeff - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, bp.coeff + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights.mat) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Brennan-Prediger Coefficient\n")
    cat("============================\n")
    cat("B-P Coefficient:", bp.coeff, "\n")
    cat("Standard error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("Weights:\n")
      utils::write.table(weights.mat, row.names = FALSE, col.names = FALSE)
      cat("\n")
    }
  }
  return(invisible(c(pa, pe, bp.coeff, stderr, p.value)))
}
