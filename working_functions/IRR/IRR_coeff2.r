##########################################################################################
#
##########################################################################################
#AGREE.COEFF2.R (September 26, 2015)
#Description: This script file contains a series of R functions for computing various agreement coefficients
#for 2 raters when the input data file is in the form of a q x q contingency table 
#(q being the number of categories) showing the distribution of subjects by rater, and by category.
#Author: Kilem L. Gwet, Ph.D. (Send comments to: gwet@agreestat.com. Thank you)
##########################################################################################
#kappa2.table: Cohen's kappa (Cohen(1960)), or weighted kappa when weights are given (Cohen(1968)), coefficient and its standard error for 2 raters when input dataset is a contingency table 
#The input data "ratings" is a qxq contingency table showing the distribution of subjects by rater, when q is the number of categories.
##########################################################################################
#' @title Compute Cohen's kappa for two raters from a contingency table
#' @description Computes Cohen's kappa, or weighted kappa when weights are given, with its standard error, confidence interval and p value, for two raters from a contingency table.
#' @param ratings q x q contingency table: the number of subjects that rater 1 (rows) and rater 2 (columns) put in each pair of categories
#' @param weights q x q matrix of agreement weights; the identity matrix (unweighted) by default
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{p_{kl}}{p_kl} the proportion of subjects that rater 1 put in category k and rater 2 in category l, and \eqn{w_{kl}}{w_kl} the weights, the proportion agreement is \eqn{p_a = \sum_k \sum_l w_{kl} p_{kl}}{pa = sum(w_kl p_kl)}.
#' Chance agreement uses the raters' own proportions: \deqn{p_e = \sum_k \sum_l w_{kl} p_{k+} p_{+l}}{pe = sum(w_kl p_k+ p_+l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n, as \code{psych::cohen.kappa()} does; the .raw functions divide by n - 1, so on the same subjects their standard error is \eqn{\sqrt{n / (n - 1)}}{sqrt(n / (n - 1))} times this one.
#' @references Cohen, J. (1960). A coefficient of agreement for nominal scales. Educational and Psychological Measurement, 20(1), 37-46.
#' Cohen, J. (1968). Weighted kappa: Nominal scale agreement provision for scaled disagreement or partial credit. Psychological Bulletin, 70(4), 213-220.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(25, 3, 2, 5, 30, 4, 1, 2, 28), nrow = 3)
#' kappa2.table(ratings = ratings)
#' kappa2.table(ratings = ratings, weights = quadratic.weights(categ = 1:3))
kappa2.table <- function(ratings, weights = diag(ncol(ratings)), conflev = 0.95, N = Inf, print = TRUE) {
  ratings <- unname(as.matrix(ratings)) # data frames and tables too, without their names in the results
  if (dim(ratings)[1] != dim(ratings)[2]) {
    stop("The contingency table should have the same number of rows and columns!")
  }
  n <- sum(ratings) # number of subjects
  f <- n / N # final population correction
  q <- ncol(ratings) # number of categories
  pa <- sum(weights * ratings / n) # proportion agreement
  pk. <- (ratings %*% rep(1, q)) / n
  p.l <- t((t(rep(1, q)) %*% ratings) / n)
  pe <- sum(weights * (pk. %*% t(p.l)))
  kappa <- (pa - pe) / (1 - pe) # weighted kappa
  # 2 raters special case variance
  pkl <- ratings / n
  pb.k <- weights %*% p.l
  pbl. <- t(weights) %*% pk.
  sum1 <- 0
  for (k in 1:q) {
    for (l in 1:q) {
      sum1 <- sum1 + pkl[k, l] * (weights[k, l] - (1 - kappa) * (pb.k[k] + pbl.[l]))^2
    }
  }
  var.kappa <- ((1 - f) / (n * (1 - pe)^2)) * (sum1 - (pa - 2 * (1 - kappa) * pe)^2)
  stderr <- sqrt(var.kappa) # kappa standard error
  p.value <- 2 * (1 - stats::pt(abs(kappa / stderr), n - 1))

  lcb <- kappa - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, kappa + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Cohen's Kappa Coefficient\n")
    cat("=========================\n")
    cat("Kappa coefficient:", kappa, "\n")
    cat("Standard error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (abs(sum(weights) - q) > 1e-13) {
      cat("\n Weights\n")
      cat(" ********\n")
      print(weights)
    }
  }
  return(invisible(c(pa, pe, kappa, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#scott2.table: Scott's pi coefficient (Scott(1955)) and its standard error for 2 raters when input dataset is a contingency table 
#-------------
#The input data "ratings" is a qxq contingency table showing the distribution of
#subjects by rater, when q is the number of categories.
#======================================================================================
#' @title Compute Scott's pi for two raters from a contingency table
#' @description Computes Scott's pi with its standard error, confidence interval and p value, for two raters from a contingency table.
#' @param ratings q x q contingency table: the number of subjects that rater 1 (rows) and rater 2 (columns) put in each pair of categories
#' @param weights q x q matrix of agreement weights; the identity matrix (unweighted) by default
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{p_{kl}}{p_kl} the proportion of subjects that rater 1 put in category k and rater 2 in category l, and \eqn{w_{kl}}{w_kl} the weights, the proportion agreement is \eqn{p_a = \sum_k \sum_l w_{kl} p_{kl}}{pa = sum(w_kl p_kl)}.
#' \eqn{\pi_k = (p_{k+} + p_{+k}) / 2}{pi_k = (p_k+ + p_+k) / 2} is the mean of the two raters' proportions in category k.
#' \deqn{p_e = \sum_k \sum_l w_{kl} \pi_k \pi_l}{pe = sum(w_kl pi_k pi_l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n, as \code{psych::cohen.kappa()} does; the .raw functions divide by n - 1, so on the same subjects their standard error is \eqn{\sqrt{n / (n - 1)}}{sqrt(n / (n - 1))} times this one.
#' @references Scott, W. A. (1955). Reliability of content analysis: The case of nominal scale coding. Public Opinion Quarterly, 19(3), 321-325.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(25, 3, 2, 5, 30, 4, 1, 2, 28), nrow = 3)
#' scott2.table(ratings = ratings)
#' scott2.table(ratings = ratings, weights = quadratic.weights(categ = 1:3))
scott2.table <- function(ratings, weights = diag(ncol(ratings)), conflev = 0.95, N = Inf, print = TRUE) {
  ratings <- unname(as.matrix(ratings)) # data frames and tables too, without their names in the results
  if (dim(ratings)[1] != dim(ratings)[2]) {
    stop("The contingency table should have the same number of rows and columns!")
  }
  n <- sum(ratings) # number of subjects
  f <- n / N # final population correction
  q <- ncol(ratings) # number of categories
  pa <- sum(weights * ratings / n) # proportion agreement

  pk. <- (ratings %*% rep(1, q)) / n
  p.l <- t((t(rep(1, q)) %*% ratings) / n)
  pi.k <- (pk. + p.l) / 2
  pe <- sum(weights * (pi.k %*% t(pi.k)))
  scott <- (pa - pe) / (1 - pe) # weighted scott's pi coefficient
  # 2 raters special case variance
  pkl <- ratings / n # p_{kl}
  pb.k <- weights %*% p.l # \ov{p}_{+k}
  pbl. <- t(weights) %*% pk. # \ov{p}_{l+}
  pbk <- (pb.k + pbl.) / 2 # \ov{p}_{k}
  sum1 <- 0
  for (k in 1:q) {
    for (l in 1:q) {
      sum1 <- sum1 + pkl[k, l] * (weights[k, l] - (1 - scott) * (pbk[k] + pbk[l]))^2
    }
  }
  var.scott <- ((1 - f) / (n * (1 - pe)^2)) * (sum1 - (pa - 2 * (1 - scott) * pe)^2)
  stderr <- sqrt(var.scott) # Scott's standard error
  p.value <- 2 * (1 - stats::pt(abs(scott / stderr), n - 1))
  lcb <- scott - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, scott + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Scott's Pi Coefficient\n")
    cat("======================\n")
    cat("Scott coefficient:", scott, "\n")
    cat("Standard error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (abs(sum(weights) - q) > 1e-13) {
      cat("\n Weights\n")
      cat(" ********\n")
      print(weights)
    }
  }
  return(invisible(c(pa, pe, scott, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#gwet.ac1.table: Gwet's AC1/Ac2 coefficient (Gwet(2008)) and its standard error for 2 raters when input dataset is a contingency table 
#-------------
#The input data "ratings" is a qxq contingency table showing the distribution of
#subjects by rater, when q is the number of categories.
#======================================================================================
#' @title Compute Gwet's AC1 for two raters from a contingency table
#' @description Computes Gwet's AC1, or AC2 when weights are given, with its standard error, confidence interval and p value, for two raters from a contingency table.
#' @param ratings q x q contingency table: the number of subjects that rater 1 (rows) and rater 2 (columns) put in each pair of categories
#' @param weights q x q matrix of agreement weights; the identity matrix (unweighted) by default
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{p_{kl}}{p_kl} the proportion of subjects that rater 1 put in category k and rater 2 in category l, and \eqn{w_{kl}}{w_kl} the weights, the proportion agreement is \eqn{p_a = \sum_k \sum_l w_{kl} p_{kl}}{pa = sum(w_kl p_kl)}.
#' \eqn{\pi_k = (p_{k+} + p_{+k}) / 2}{pi_k = (p_k+ + p_+k) / 2} is the mean of the two raters' proportions in category k.
#' With \eqn{T_w = \sum_k \sum_l w_{kl}}{Tw = sum of the weights}: \deqn{p_e = \frac{T_w}{q(q-1)} \sum_k \pi_k (1 - \pi_k)}{pe = Tw / (q (q - 1)) * sum(pi_k (1 - pi_k))}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n, as \code{psych::cohen.kappa()} does; the .raw functions divide by n - 1, so on the same subjects their standard error is \eqn{\sqrt{n / (n - 1)}}{sqrt(n / (n - 1))} times this one.
#' @references Gwet, K. L. (2008). Computing inter-rater reliability and its variance in the presence of high agreement. British Journal of Mathematical and Statistical Psychology, 61(1), 29-48.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(25, 3, 2, 5, 30, 4, 1, 2, 28), nrow = 3)
#' gwet.ac1.table(ratings = ratings)
#' gwet.ac1.table(ratings = ratings, weights = quadratic.weights(categ = 1:3))
gwet.ac1.table <- function(ratings, weights = diag(ncol(ratings)), conflev = 0.95, N = Inf, print = TRUE) {
  ratings <- unname(as.matrix(ratings)) # data frames and tables too, without their names in the results
  if (dim(ratings)[1] != dim(ratings)[2]) {
    stop("The contingency table should have the same number of rows and columns!")
  }
  n <- sum(ratings) # number of subjects
  f <- n / N # final population correction
  q <- ncol(ratings) # number of categories
  pa <- sum(weights * ratings / n) # proportion agreement
  pk. <- (ratings %*% rep(1, q)) / n
  p.l <- t((t(rep(1, q)) %*% ratings) / n)
  pi.k <- (pk. + p.l) / 2
  tw <- sum(weights)
  pe <- tw * sum(pi.k * (1 - pi.k)) / (q * (q - 1))
  gwet.ac1 <- (pa - pe) / (1 - pe) # gwet's ac1/ac2 coefficient
  # calculation of variance - standard error - confidence interval - p-value
  pkl <- ratings / n # p_{kl}
  sum1 <- 0
  for (k in 1:q) {
    for (l in 1:q) {
      sum1 <- sum1 + pkl[k, l] * (weights[k, l] - 2 * (1 - gwet.ac1) * tw * (1 - (pi.k[k] + pi.k[l]) / 2) / (q * (q - 1)))^2
    }
  }
  var.gwet <- ((1 - f) / (n * (1 - pe)^2)) * (sum1 - (pa - 2 * (1 - gwet.ac1) * pe)^2)
  stderr <- sqrt(var.gwet) # ac1's standard error
  p.value <- 2 * (1 - stats::pt(abs(gwet.ac1 / stderr), n - 1))
  lcb <- gwet.ac1 - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, gwet.ac1 + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    if (abs(sum(weights) - q) > 1e-13) {
      cat("Gwet's AC2 Coefficient\n")
      cat("==========================\n")
      cat("AC2 coefficient:", gwet.ac1, "\n")
      cat("Standard error:", stderr, "\n")
      cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
      cat("P-value: ", p.value, "\n")
      cat(proportion, "agreement:", pa, "\n")
      cat(proportion, "chance agreement:", pe, "\n")
      cat("\n Weights\n")
      cat(" ********\n")
      print(weights)
    } else {
      cat("Gwet's AC1 Coefficient\n")
      cat("==========================\n")
      cat("AC1 coefficient:", gwet.ac1, "\n")
      cat("Standard error:", stderr, "\n")
      cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
      cat("P-value: ", p.value, "\n")
      cat(proportion, "agreement:", pa, "\n")
      cat(proportion, "chance agreement:", pe, "\n")
    }
  }
  return(invisible(c(pa, pe, gwet.ac1, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#bp2.table: Brennan-Prediger coefficient (Brennan & Prediger (1981)) and its standard error for 2 raters when input dataset is a contingency table 
#-------------
#The input data "ratings" is a qxq contingency table showing the distribution of
#subjects by rater, when q is the number of categories.
#======================================================================================
#' @title Compute the Brennan-Prediger coefficient for two raters from a contingency table
#' @description Computes the Brennan-Prediger coefficient with its standard error, confidence interval and p value, for two raters from a contingency table.
#' @param ratings q x q contingency table: the number of subjects that rater 1 (rows) and rater 2 (columns) put in each pair of categories
#' @param weights q x q matrix of agreement weights; the identity matrix (unweighted) by default
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{p_{kl}}{p_kl} the proportion of subjects that rater 1 put in category k and rater 2 in category l, and \eqn{w_{kl}}{w_kl} the weights, the proportion agreement is \eqn{p_a = \sum_k \sum_l w_{kl} p_{kl}}{pa = sum(w_kl p_kl)}.
#' With \eqn{T_w = \sum_k \sum_l w_{kl}}{Tw = sum of the weights}: \deqn{p_e = \frac{T_w}{q^2}}{pe = Tw / q^2}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n, as \code{psych::cohen.kappa()} does; the .raw functions divide by n - 1, so on the same subjects their standard error is \eqn{\sqrt{n / (n - 1)}}{sqrt(n / (n - 1))} times this one.
#' @references Brennan, R. L., & Prediger, D. J. (1981). Coefficient kappa: Some uses, misuses, and alternatives. Educational and Psychological Measurement, 41(3), 687-699.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(25, 3, 2, 5, 30, 4, 1, 2, 28), nrow = 3)
#' bp2.table(ratings = ratings)
#' bp2.table(ratings = ratings, weights = quadratic.weights(categ = 1:3))
bp2.table <- function(ratings, weights = diag(ncol(ratings)), conflev = 0.95, N = Inf, print = TRUE) {
  ratings <- unname(as.matrix(ratings)) # data frames and tables too, without their names in the results
  if (dim(ratings)[1] != dim(ratings)[2]) {
    stop("The contingency table should have the same number of rows and columns!")
  }
  n <- sum(ratings) # number of subjects
  f <- n / N # final population correction
  q <- ncol(ratings) # number of categories
  pa <- sum(weights * ratings / n) # proportion agreement
  tw <- sum(weights)
  pe <- tw / (q^2)
  bp.coeff <- (pa - pe) / (1 - pe) # Brennan-Prediger coefficient
  # calculation of variance - standard error - confidence interval - p-value
  pkl <- ratings / n # p_{kl}
  sum1 <- 0
  for (k in 1:q) {
    for (l in 1:q) {
      sum1 <- sum1 + pkl[k, l] * weights[k, l]^2
    }
  }
  var.bp <- ((1 - f) / (n * (1 - pe)^2)) * (sum1 - pa^2)
  stderr <- sqrt(var.bp) # bp's standard error
  p.value <- 2 * (1 - stats::pt(abs(bp.coeff / stderr), n - 1))
  lcb <- bp.coeff - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, bp.coeff + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Brennan-Prediger Coefficient\n")
    cat("============================\n")
    cat("B-P coefficient:", bp.coeff, "\n")
    cat("Standard error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (abs(sum(weights) - q) > 1e-13) {
      cat("\n Weights\n")
      cat(" ********\n")
      print(weights)
    }
  }
  return(invisible(c(pa, pe, bp.coeff, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#krippen2.table:	Krippendorff's alpha coefficient and its standard error for 2 raters when input dataset is a contingency table. 
#Krippendorff, K. (1970). "Estimating the reliability, systematic error, and random error of interval data," Educational and Psychological Measurement, 30, 61-70.
#--------------------------------------------------------------------------------------
#The input data "ratings" is a qxq contingency table showing the distribution of subjects by rater, when q is the number of categories.
#======================================================================================
#' @title Compute Krippendorff's alpha for two raters from a contingency table
#' @description Computes Krippendorff's alpha with its standard error, confidence interval and p value, for two raters from a contingency table.
#' @param ratings q x q contingency table: the number of subjects that rater 1 (rows) and rater 2 (columns) put in each pair of categories
#' @param weights q x q matrix of agreement weights; the identity matrix (unweighted) by default
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @return invisible vector of the proportion agreement (adjusted), the proportion chance agreement, the coefficient, its standard error and its p value
#' @details With \eqn{p_{kl}}{p_kl} the proportion of subjects that rater 1 put in category k and rater 2 in category l, and \eqn{w_{kl}}{w_kl} the weights, the observed agreement is \eqn{p'_a = \sum_k \sum_l w_{kl} p_{kl}}{pa0 = sum(w_kl p_kl)}.
#' Krippendorff's alpha adjusts it for the sample size: \deqn{p_a = (1 - \epsilon) p'_a + \epsilon, \quad \epsilon = \frac{1}{2n}}{pa = (1 - epsilon) pa0 + epsilon, epsilon = 1 / (2n)}
#' \eqn{\pi_k = (p_{k+} + p_{+k}) / 2}{pi_k = (p_k+ + p_+k) / 2} is the mean of the two raters' proportions in category k.
#' \deqn{p_e = \sum_k \sum_l w_{kl} \pi_k \pi_l}{pe = sum(w_kl pi_k pi_l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n, as \code{psych::cohen.kappa()} does; the .raw functions divide by n - 1, so on the same subjects their standard error is \eqn{\sqrt{n / (n - 1)}}{sqrt(n / (n - 1))} times this one.
#' @references Krippendorff, K. (1970). Estimating the reliability, systematic error, and random error of interval data. Educational and Psychological Measurement, 30(1), 61-70.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt
#' @keywords reliability
#' @export
#' @examples
#' ratings <- matrix(c(25, 3, 2, 5, 30, 4, 1, 2, 28), nrow = 3)
#' krippen2.table(ratings = ratings)
#' krippen2.table(ratings = ratings, weights = quadratic.weights(categ = 1:3))
krippen2.table <- function(ratings, weights = diag(ncol(ratings)), conflev = 0.95, N = Inf, print = TRUE) {
  ratings <- unname(as.matrix(ratings)) # data frames and tables too, without their names in the results
  if (dim(ratings)[1] != dim(ratings)[2]) {
    stop("The contingency table should have the same number of rows and columns!")
  }
  n <- sum(ratings) # number of subjects
  f <- n / N # final population correction
  q <- ncol(ratings) # number of categories
  epsi <- 1 / (2 * n)
  pa0 <- sum(weights * ratings / n)
  pa <- (1 - epsi) * pa0 + epsi # proportion agreement
  pk. <- (ratings %*% rep(1, q)) / n
  p.l <- t((t(rep(1, q)) %*% ratings) / n)
  pi.k <- (pk. + p.l) / 2
  pe <- sum(weights * (pi.k %*% t(pi.k)))
  kripp.coeff <- (pa - pe) / (1 - pe) # weighted Krippen's alpha coefficient
  # calculating variance
  kcoeff <- (pa0 - pe) / (1 - pe)
  pkl <- ratings / n # p_{kl}
  pb.k <- weights %*% p.l # \ov{p}_{+k}
  pbl. <- t(weights) %*% pk. # \ov{p}_{l+}
  pbk <- (pb.k + pbl.) / 2 # \ov{p}_{k}
  sum1 <- 0
  for (k in 1:q) {
    for (l in 1:q) {
      sum1 <- sum1 + pkl[k, l] * (weights[k, l] - (1 - kcoeff) * (pbk[k] + pbk[l]))^2
    }
  }
  var.kripp <- ((1 - f) / (n * (1 - pe)^2)) * (sum1 - (pa0 - 2 * (1 - kcoeff) * pe)^2)
  stderr <- sqrt(var.kripp) # Kripp. alpha's standard error
  p.value <- 2 * (1 - stats::pt(abs(kripp.coeff / stderr), n - 1))
  lcb <- kripp.coeff - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, kripp.coeff + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Krippendorff's alpha Coefficient\n")
    cat("================================\n")
    cat("Alpha coefficient:", kripp.coeff, "\n")
    cat("Standard error:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval: (", lcb, ",", ucb, ")\n")
    cat("P-value: ", p.value, "\n")
    cat(proportion, "agreement, observed:", pa0, "\n")
    cat(proportion, "agreement, adjusted (1 - 1/(2n)) * observed + 1/(2n):", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (abs(sum(weights) - q) > 1e-13) {
      cat("\n Weights\n")
      cat(" ********\n")
      print(weights)
    }
  }
  return(invisible(c(pa, pe, kripp.coeff, stderr, p.value)))
}
