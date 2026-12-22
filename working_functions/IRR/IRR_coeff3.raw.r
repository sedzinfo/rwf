##########################################################################################
#
##########################################################################################
#AGREE.COEFF3.RAW.R (September 24,2015)
#Description: This script file contains a series of R functions for computing various agreement coefficients for multiple raters (2 or more) 
#when the input data file is in the form of nxr matrix or data frame showing the actual ratings each rater (column) assigned to each subject (in row).
#That is n = number of subjects,and r = number of raters. A typical table entry (i,g) represents the rating associated with subject i and rater g. 
#Author: Kilem L. Gwet,Ph.D. (Send comments to: gwet@agreestat.com. Thank you)
# ==============================================================
# This is an r function for trimming leading and trealing blanks
# ==============================================================
trim<-function(x) { gsub("(^[[:space:]]+|[[:space:]]+$)","",x) }
#===========================================================================================
#gwet.ac1.raw: Gwet's AC1/Ac2 coefficient (Gwet(2008)) and its standard error for multiple raters when input dataset is a nxr matrix of alphanumeric ratings from n subjects and r raters 
#The input data "ratings" is a nxr data frame of raw alphanumeric ratings from n subjects and r raters. Exclude all subjects that are not rated by any rater.
#Gwet,K. L. (2008). "Computing inter-rater reliability and its variance in the presence of high agreement." British Journal of Mathematical and Statistical Psychology,61,29-48.
#============================================================================================
#' @title Compute Gwet's AC1 for several raters from raw ratings
#' @description Computes Gwet's AC1, or AC2 when weights are given, with its standard error, confidence interval and p value, for several raters from their raw ratings.
#' @param ratings n x r data frame or matrix: the rating of each subject (row) by each rater (column), \code{NA} when missing; subjects rated by no rater are left out
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @param categ the categories of the rating scale, such as \code{1:5}; numbers are sorted, text is taken in the order given; when \code{NULL}, the levels of factor ratings, the sorted values of numeric ratings, or text ratings in the order they first appear. q counts these categories, so give the full scale when some categories were never used
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details The ratings are first turned into \eqn{r_{ik}}{r_ik}, the number of raters who put subject i in category k. With \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' \eqn{\pi_k = \frac{1}{n} \sum_i r_{ik} / r_i}{pi_k = mean_i(r_ik / r_i)} is the mean proportion of raters who put a subject in category k.
#' With \eqn{T_w = \sum_k \sum_l w_{kl}}{Tw = sum of the weights}: \deqn{p_e = \frac{T_w}{q(q-1)} \sum_k \pi_k (1 - \pi_k)}{pe = Tw / (q (q - 1)) * sum(pi_k (1 - pi_k))}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n - 1; the .table functions for two raters divide by n, as \code{psych::cohen.kappa()} does, so on the same subjects their standard error is \eqn{\sqrt{(n - 1) / n}}{sqrt((n - 1) / n)} times this one.
#' @references Gwet, K. L. (2008). Computing inter-rater reliability and its variance in the presence of high agreement. British Journal of Mathematical and Statistical Psychology, 61(1), 29-48.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt na.omit
#' @keywords reliability
#' @export
#' @examples
#' ratings <- data.frame(
#'   rater1 = c(1, 2, 1, 3, 2, 1),
#'   rater2 = c(1, 2, 2, 3, 2, 1),
#'   rater3 = c(1, 2, 1, 3, NA, 1)
#' )
#' gwet.ac1.raw(ratings = ratings)
#' gwet.ac1.raw(ratings = ratings, weights = "quadratic")
gwet.ac1.raw <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE, categ = NULL) {
  ratings.mat <- as.matrix(ratings)
  # subjects with no rating (NA or empty text) are left out
  rated <- rowSums(!is.na(ratings.mat) & trimws(ratings.mat) != "") > 0
  ratings.mat <- ratings.mat[rated, , drop = FALSE]
  n <- nrow(ratings.mat) # number of subjects
  r <- ncol(ratings.mat) # number of raters
  f <- n / N # final population correction
  # the categories in scale order: categ when given, else the levels of factor ratings,
  # the sorted values of numeric ratings, or text in the order it first appears
  if (is.null(categ)) {
    factor_levels <- unique(unlist(lapply(as.data.frame(ratings), levels)))
    categ.init <- unique(as.vector(ratings.mat))
    if (length(factor_levels) > 0) {
      categ <- factor_levels
    } else if (is.numeric(categ.init)) {
      categ <- sort(as.vector(stats::na.omit(categ.init)))
    } else {
      categ.init <- trim(categ.init) # trim vector elements to remove leading and trailing blanks
      categ <- stats::na.omit(categ.init[nchar(categ.init) > 0])
      if (!identical(weights, "unweighted")) {
        warning("text ratings have no order, so the weights use the categories in the order they first appear; give categ for the order of the scale")
      }
    }
  } else if (is.numeric(categ)) {
    categ <- sort(categ) # the weights use the sorted values
  }
  q <- length(categ)
  # creating the weights matrix
  if (is.character(weights)) {
    if (weights == "quadratic") {
      weights.mat <- quadratic.weights(categ)
    } else if (weights == "ordinal") {
      weights.mat <- ordinal.weights(categ)
    } else if (weights == "linear") {
      weights.mat <- linear.weights(categ)
    } else if (weights == "radical") {
      weights.mat <- radical.weights(categ)
    } else if (weights == "ratio") {
      weights.mat <- ratio.weights(categ)
    } else if (weights == "circular") {
      weights.mat <- circular.weights(categ)
    } else if (weights == "bipolar") {
      weights.mat <- bipolar.weights(categ)
    } else {
      weights.mat <- identity.weights(categ)
    }
  } else {
    weights.mat <- as.matrix(weights)
  }
  # creating the nxq agreement matrix representing the distribution of raters by subjects and category
  agree.mat <- matrix(0, nrow = n, ncol = q)
  if (is.character(ratings.mat)) ratings.mat <- trim(ratings.mat)
  for (k in 1:q) {
    k.mis <- (ratings.mat == categ[k])
    in.categ.k <- replace(k.mis, is.na(k.mis), FALSE)
    agree.mat[, k] <- in.categ.k %*% rep(1, r)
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
  # calculating variance,stderr & p-value of gwet's ac1 coefficient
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
    if (is.character(weights) && weights == "unweighted") {
      cat("Gwet's AC1 Coefficient\n")
      cat("======================\n")
      cat("AC1 coefficient:", gwet.ac1, "\n")
      cat("Standard Error/Subjects:", stderr, "\n")
      cat(conflev * 100, "% Confidence Interval/Subjects: (", lcb, ",", ucb, ")\n")
      cat("P-value/Subjects: ", p.value, "\n")
      cat(proportion, "agreement:", pa, "\n")
      cat(proportion, "chance agreement:", pe, "\n")
    } else {
      cat("Gwet's AC2 Coefficient\n")
      cat("==========================\n")
      cat("AC2 coefficient:", gwet.ac1, "\n")
      cat("Standard Error/Subjects:", stderr, "\n")
      cat(conflev * 100, "% Confidence Interval/Subjects: (", lcb, ",", ucb, ")\n")
      cat("P-value/Subjects: ", p.value, "\n")
      cat(proportion, "agreement:", pa, "\n")
      cat(proportion, "chance agreement:", pe, "\n")
      cat("\n")
      if (!is.numeric(weights)) {
        cat("Weights: ", weights, "\n")
        cat("---------------------------\n")
      } else {
        cat("Weights: Custom Weights\n")
        cat("---------------------------\n")
      }
      print(weights.mat)
    }
  }
  return(invisible(c(pa, pe, gwet.ac1, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#=====================================================================================
#fleiss.kappa.raw: This function computes Fleiss' generalized kappa coefficient (see Fleiss(1971)) and its standard error for 3 raters or more 
#when input dataset is a nxr matrix of alphanumeric ratings from n subjects and r raters.
#The input data "ratings" is a nxr data frame of raw alphanumeric ratings from n subjects and r raters. Exclude all subjects that are not rated by any rater.
#Fleiss,J. L. (1981). Statistical Methods for Rates and Proportions. John Wiley & Sons.
#======================================================================================
#' @title Compute Fleiss' kappa for several raters from raw ratings
#' @description Computes Fleiss' generalized kappa with its standard error, confidence interval and p value, for several raters from their raw ratings.
#' @param ratings n x r data frame or matrix: the rating of each subject (row) by each rater (column), \code{NA} when missing; subjects rated by no rater are left out
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @param categ the categories of the rating scale, such as \code{1:5}; numbers are sorted, text is taken in the order given; when \code{NULL}, the levels of factor ratings, the sorted values of numeric ratings, or text ratings in the order they first appear. q counts these categories, so give the full scale when some categories were never used
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details The ratings are first turned into \eqn{r_{ik}}{r_ik}, the number of raters who put subject i in category k. With \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' \eqn{\pi_k = \frac{1}{n} \sum_i r_{ik} / r_i}{pi_k = mean_i(r_ik / r_i)} is the mean proportion of raters who put a subject in category k.
#' \deqn{p_e = \sum_k \sum_l w_{kl} \pi_k \pi_l}{pe = sum(w_kl pi_k pi_l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n - 1; the .table functions for two raters divide by n, as \code{psych::cohen.kappa()} does, so on the same subjects their standard error is \eqn{\sqrt{(n - 1) / n}}{sqrt((n - 1) / n)} times this one.
#' @references Fleiss, J. L. (1971). Measuring nominal scale agreement among many raters. Psychological Bulletin, 76(5), 378-382.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt na.omit
#' @keywords reliability
#' @export
#' @examples
#' ratings <- data.frame(
#'   rater1 = c(1, 2, 1, 3, 2, 1),
#'   rater2 = c(1, 2, 2, 3, 2, 1),
#'   rater3 = c(1, 2, 1, 3, NA, 1)
#' )
#' fleiss.kappa.raw(ratings = ratings)
#' fleiss.kappa.raw(ratings = ratings, weights = "quadratic")
fleiss.kappa.raw <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE, categ = NULL) {
  ratings.mat <- as.matrix(ratings)
  # subjects with no rating (NA or empty text) are left out
  rated <- rowSums(!is.na(ratings.mat) & trimws(ratings.mat) != "") > 0
  ratings.mat <- ratings.mat[rated, , drop = FALSE]
  n <- nrow(ratings.mat) # number of subjects
  r <- ncol(ratings.mat) # number of raters
  f <- n / N # final population correction
  # the categories in scale order: categ when given, else the levels of factor ratings,
  # the sorted values of numeric ratings, or text in the order it first appears
  if (is.null(categ)) {
    factor_levels <- unique(unlist(lapply(as.data.frame(ratings), levels)))
    categ.init <- unique(as.vector(ratings.mat))
    if (length(factor_levels) > 0) {
      categ <- factor_levels
    } else if (is.numeric(categ.init)) {
      categ <- sort(as.vector(stats::na.omit(categ.init)))
    } else {
      categ.init <- trim(categ.init) # trim vector elements to remove leading and trailing blanks
      categ <- stats::na.omit(categ.init[nchar(categ.init) > 0])
      if (!identical(weights, "unweighted")) {
        warning("text ratings have no order, so the weights use the categories in the order they first appear; give categ for the order of the scale")
      }
    }
  } else if (is.numeric(categ)) {
    categ <- sort(categ) # the weights use the sorted values
  }
  q <- length(categ)
  # creating the weights matrix
  if (is.character(weights)) {
    if (weights == "quadratic") {
      weights.mat <- quadratic.weights(categ)
    } else if (weights == "ordinal") {
      weights.mat <- ordinal.weights(categ)
    } else if (weights == "linear") {
      weights.mat <- linear.weights(categ)
    } else if (weights == "radical") {
      weights.mat <- radical.weights(categ)
    } else if (weights == "ratio") {
      weights.mat <- ratio.weights(categ)
    } else if (weights == "circular") {
      weights.mat <- circular.weights(categ)
    } else if (weights == "bipolar") {
      weights.mat <- bipolar.weights(categ)
    } else {
      weights.mat <- identity.weights(categ)
    }
  } else {
    weights.mat <- as.matrix(weights)
  }
  # creating the nxq agreement matrix representing the distribution of raters by subjects and category
  agree.mat <- matrix(0, nrow = n, ncol = q)
  if (is.character(ratings.mat)) ratings.mat <- trim(ratings.mat)
  for (k in 1:q) {
    k.mis <- (ratings.mat == categ[k])
    in.categ.k <- replace(k.mis, is.na(k.mis), FALSE)
    agree.mat[, k] <- in.categ.k %*% rep(1, r)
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
  # calculating variance,stderr & p-value of Fleiss' kappa coefficient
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
    cat("Fleiss kappa coefficient:", fleiss.kappa, "\n")
    cat("Standard Error/Subjects:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval/Subjects: (", lcb, ",", ucb, ")\n")
    cat("P-value/Subjects: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("\n")
      if (!is.numeric(weights)) {
        cat("Weights: ", weights, "\n")
        cat("---------------------------\n")
      } else {
        cat("Weights: Custom Weights\n")
        cat("---------------------------\n")
      }
      print(weights.mat)
    }
  }
  return(invisible(c(pa, pe, fleiss.kappa, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#=====================================================================================
#krippen.alpha.raw: This function computes Krippendorff's alpha coefficient (see Krippendorff(1970,1980)) and its standard error for 3 raters or more
#when input dataset is a nxr matrix of alphanumeric ratings from n subjects and r raters.
#-------------
#The algorithm used to compute krippendorff's alpha is very different from anything that was published on this topic. Instead, it follows the equations presented by K. Gwet (2014)
#The input data "ratings" is a nxr data frame of raw alphanumeric ratings from n subjects and r raters. Exclude all subjects that are not rated by any rater.
#Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#Krippendorff (1970). "Bivariate agreement coefficients for reliability of data." Sociological Methodology,2,139-150
#Krippendorff (1980). Content analysis: An introduction to its methodology (2nd ed.),New-bury Park,CA: Sage.
#======================================================================================
#' @title Compute Krippendorff's alpha for several raters from raw ratings
#' @description Computes Krippendorff's alpha with its standard error, confidence interval and p value, for several raters from their raw ratings.
#' @param ratings n x r data frame or matrix: the rating of each subject (row) by each rater (column), \code{NA} when missing; subjects rated by no rater are left out
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @param categ the categories of the rating scale, such as \code{1:5}; numbers are sorted, text is taken in the order given; when \code{NULL}, the levels of factor ratings, the sorted values of numeric ratings, or text ratings in the order they first appear. q counts these categories, so give the full scale when some categories were never used
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details The ratings are first turned into \eqn{r_{ik}}{r_ik}, the number of raters who put subject i in category k. Here \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more.
#' Krippendorff's alpha adjusts the agreement of the subjects rated by two raters or more, with \eqn{\bar{r}}{rbar} their mean number of raters and \eqn{\epsilon = 1 / \sum_i r_i}{epsilon = 1 / sum(r_i)}: \deqn{p_a = (1 - \epsilon) \frac{1}{n} \sum_i \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{\bar{r} (r_i - 1)} + \epsilon}{pa = (1 - epsilon) * mean_i sum_k r_ik (r*_ik - 1) / (rbar (r_i - 1)) + epsilon}with \eqn{\pi_k = \frac{1}{n} \sum_i r_{ik} / \bar{r}}{pi_k = mean_i(r_ik) / rbar} in \deqn{p_e = \sum_k \sum_l w_{kl} \pi_k \pi_l}{pe = sum(w_kl pi_k pi_l)}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n - 1; the .table functions for two raters divide by n, as \code{psych::cohen.kappa()} does, so on the same subjects their standard error is \eqn{\sqrt{(n - 1) / n}}{sqrt((n - 1) / n)} times this one.
#' @references Krippendorff, K. (1970). Estimating the reliability, systematic error, and random error of interval data. Educational and Psychological Measurement, 30(1), 61-70.
#' Krippendorff, K. (1980). Content analysis: An introduction to its methodology. Sage.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt na.omit
#' @keywords reliability
#' @export
#' @examples
#' ratings <- data.frame(
#'   rater1 = c(1, 2, 1, 3, 2, 1),
#'   rater2 = c(1, 2, 2, 3, 2, 1),
#'   rater3 = c(1, 2, 1, 3, NA, 1)
#' )
#' krippen.alpha.raw(ratings = ratings)
#' krippen.alpha.raw(ratings = ratings, weights = "quadratic")
krippen.alpha.raw <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE, categ = NULL) {
  ratings.mat <- as.matrix(ratings)
  # subjects with no rating (NA or empty text) are left out
  rated <- rowSums(!is.na(ratings.mat) & trimws(ratings.mat) != "") > 0
  ratings.mat <- ratings.mat[rated, , drop = FALSE]
  n <- nrow(ratings.mat) # number of subjects
  r <- ncol(ratings.mat) # number of raters
  f <- n / N # final population correction
  # the categories in scale order: categ when given, else the levels of factor ratings,
  # the sorted values of numeric ratings, or text in the order it first appears
  if (is.null(categ)) {
    factor_levels <- unique(unlist(lapply(as.data.frame(ratings), levels)))
    categ.init <- unique(as.vector(ratings.mat))
    if (length(factor_levels) > 0) {
      categ <- factor_levels
    } else if (is.numeric(categ.init)) {
      categ <- sort(as.vector(stats::na.omit(categ.init)))
    } else {
      categ.init <- trim(categ.init) # trim vector elements to remove leading and trailing blanks
      categ <- stats::na.omit(categ.init[nchar(categ.init) > 0])
      if (!identical(weights, "unweighted")) {
        warning("text ratings have no order, so the weights use the categories in the order they first appear; give categ for the order of the scale")
      }
    }
  } else if (is.numeric(categ)) {
    categ <- sort(categ) # the weights use the sorted values
  }
  q <- length(categ)
  # creating the weights matrix
  if (is.character(weights)) {
    if (weights == "quadratic") {
      weights.mat <- quadratic.weights(categ)
    } else if (weights == "ordinal") {
      weights.mat <- ordinal.weights(categ)
    } else if (weights == "linear") {
      weights.mat <- linear.weights(categ)
    } else if (weights == "radical") {
      weights.mat <- radical.weights(categ)
    } else if (weights == "ratio") {
      weights.mat <- ratio.weights(categ)
    } else if (weights == "circular") {
      weights.mat <- circular.weights(categ)
    } else if (weights == "bipolar") {
      weights.mat <- bipolar.weights(categ)
    } else {
      weights.mat <- identity.weights(categ)
    }
  } else {
    weights.mat <- as.matrix(weights)
  }
  # creating the nxq agreement matrix representing the distribution of raters by subjects and category
  agree.mat <- matrix(0, nrow = n, ncol = q)
  if (is.character(ratings.mat)) ratings.mat <- trim(ratings.mat)
  for (k in 1:q) {
    k.mis <- (ratings.mat == categ[k])
    in.categ.k <- replace(k.mis, is.na(k.mis), FALSE)
    agree.mat[, k] <- in.categ.k %*% rep(1, r)
  }
  agree.mat.w <- t(weights.mat %*% t(agree.mat))
  n.tot <- nrow(agree.mat)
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
  # calculating variance,stderr & p-value of Krippendorff's alpha coefficient
  den.ivec <- ri.mean * (ri.vec - 1)
  pa.ivec <- sum.q / den.ivec
  pa.v <- mean(pa.ivec)
  pa.ivec <- pa.ivec - pa.v * (ri.vec - ri.mean) / ri.mean
  krippen.ivec <- (pa.ivec - pe) / (1 - pe)
  pi.vec.wk. <- weights.mat %*% pi.vec
  pi.vec.w.k <- t(weights.mat) %*% pi.vec
  pi.vec.w <- (pi.vec.wk. + pi.vec.w.k) / 2
  pe.ivec <- (agree.mat %*% pi.vec.w) / ri.mean - pe * (ri.vec - ri.mean) / ri.mean
  kalpha <- mean(krippen.ivec)
  krippen.ivec.x <- krippen.ivec - 2 * (1 - kalpha) * (pe.ivec - pe) / (1 - pe)
  var.krippen <- ((1 - f) / (n * (n - 1))) * sum((krippen.ivec.x - kalpha)^2)
  stderr <- sqrt(var.krippen) # alpha's standard error
  p.value <- 2 * (1 - stats::pt(abs(krippen.alpha / stderr), n.tot - 1))
  lcb <- krippen.alpha - stderr * stats::qt(1 - (1 - conflev) / 2, n.tot - 1) # lower confidence bound
  ucb <- min(1, krippen.alpha + stderr * stats::qt(1 - (1 - conflev) / 2, n.tot - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights.mat) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Krippendorff's Alpha Coefficient\n")
    cat("==========================\n")
    cat("Krippendorff alpha coefficient:", krippen.alpha, "\n")
    cat("Standard Error/Subjects:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval/Subjects: (", lcb, ",", ucb, ")\n")
    cat("P-value/Subjects: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("\n")
      if (!is.numeric(weights)) {
        cat("Weights: ", weights, "\n")
        cat("---------------------------\n")
      } else {
        cat("Weights: Custom Weights\n")
        cat("---------------------------\n")
      }
      print(weights.mat)
    }
  }
  return(invisible(c(pa, pe, krippen.alpha, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#===========================================================================================
#conger.kappa.raw: Conger's kappa coefficient (see Conger(1980)) and its standard error for multiple raters when input dataset is a nxr matrix of alphanumeric ratings
#from n subjects and r raters 
#-------------
#The input data "ratings" is a nxr data frame of raw alphanumeric ratings from n subjects and r raters. Exclude all subjects that are not rated by any rater.
#Conger,A. J. (1980),``Integration and Generalization of Kappas for Multiple Raters," Psychological Bulletin,88,322-328.
#======================================================================================
#' @title Compute Conger's kappa for several raters from raw ratings
#' @description Computes Conger's kappa with its standard error, confidence interval and p value, for several raters from their raw ratings.
#' @param ratings n x r data frame or matrix: the rating of each subject (row) by each rater (column), \code{NA} when missing; subjects rated by no rater are left out
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @param categ the categories of the rating scale, such as \code{1:5}; numbers are sorted, text is taken in the order given; when \code{NULL}, the levels of factor ratings, the sorted values of numeric ratings, or text ratings in the order they first appear. q counts these categories, so give the full scale when some categories were never used
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details The ratings are first turned into \eqn{r_{ik}}{r_ik}, the number of raters who put subject i in category k. With \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' With \eqn{p_{gk}}{p_gk} the proportion of subjects that rater g put in category k, \eqn{\bar{p}_k}{pbar_k} its mean over the r raters and \eqn{s_{kl}}{s_kl} the covariance over raters of \eqn{p_{gk}}{p_gk} and \eqn{p_{gl}}{p_gl}: \deqn{p_e = \sum_k \sum_l w_{kl} \left(\bar{p}_k \bar{p}_l - \frac{s_{kl}}{r}\right)}{pe = sum(w_kl (pbar_k pbar_l - s_kl / r))}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n - 1; the .table functions for two raters divide by n, as \code{psych::cohen.kappa()} does, so on the same subjects their standard error is \eqn{\sqrt{(n - 1) / n}}{sqrt((n - 1) / n)} times this one.
#' @references Conger, A. J. (1980). Integration and generalization of kappas for multiple raters. Psychological Bulletin, 88(2), 322-328.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt na.omit
#' @keywords reliability
#' @export
#' @examples
#' ratings <- data.frame(
#'   rater1 = c(1, 2, 1, 3, 2, 1),
#'   rater2 = c(1, 2, 2, 3, 2, 1),
#'   rater3 = c(1, 2, 1, 3, NA, 1)
#' )
#' conger.kappa.raw(ratings = ratings)
#' conger.kappa.raw(ratings = ratings, weights = "quadratic")
conger.kappa.raw <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE, categ = NULL) {
  ratings.mat <- as.matrix(ratings)
  # subjects with no rating (NA or empty text) are left out
  rated <- rowSums(!is.na(ratings.mat) & trimws(ratings.mat) != "") > 0
  ratings.mat <- ratings.mat[rated, , drop = FALSE]
  n <- nrow(ratings.mat) # number of subjects
  r <- ncol(ratings.mat) # number of raters
  f <- n / N # final population correction
  # the categories in scale order: categ when given, else the levels of factor ratings,
  # the sorted values of numeric ratings, or text in the order it first appears
  if (is.null(categ)) {
    factor_levels <- unique(unlist(lapply(as.data.frame(ratings), levels)))
    categ.init <- unique(as.vector(ratings.mat))
    if (length(factor_levels) > 0) {
      categ <- factor_levels
    } else if (is.numeric(categ.init)) {
      categ <- sort(as.vector(stats::na.omit(categ.init)))
    } else {
      categ.init <- trim(categ.init) # trim vector elements to remove leading and trailing blanks
      categ <- stats::na.omit(categ.init[nchar(categ.init) > 0])
      if (!identical(weights, "unweighted")) {
        warning("text ratings have no order, so the weights use the categories in the order they first appear; give categ for the order of the scale")
      }
    }
  } else if (is.numeric(categ)) {
    categ <- sort(categ) # the weights use the sorted values
  }
  q <- length(categ)
  # creating the weights matrix
  if (is.character(weights)) {
    if (weights == "quadratic") {
      weights.mat <- quadratic.weights(categ)
    } else if (weights == "ordinal") {
      weights.mat <- ordinal.weights(categ)
    } else if (weights == "linear") {
      weights.mat <- linear.weights(categ)
    } else if (weights == "radical") {
      weights.mat <- radical.weights(categ)
    } else if (weights == "ratio") {
      weights.mat <- ratio.weights(categ)
    } else if (weights == "circular") {
      weights.mat <- circular.weights(categ)
    } else if (weights == "bipolar") {
      weights.mat <- bipolar.weights(categ)
    } else {
      weights.mat <- identity.weights(categ)
    }
  } else {
    weights.mat <- as.matrix(weights)
  }
  # creating the nxq agreement matrix representing the distribution of raters by subjects and category
  agree.mat <- matrix(0, nrow = n, ncol = q)
  if (is.character(ratings.mat)) ratings.mat <- trim(ratings.mat)
  for (k in 1:q) {
    k.mis <- (ratings.mat == categ[k])
    in.categ.k <- replace(k.mis, is.na(k.mis), FALSE)
    agree.mat[, k] <- in.categ.k %*% rep(1, r)
  }
  agree.mat.w <- t(weights.mat %*% t(agree.mat))
  # creating the rxq rater-category matrix representing the distribution of subjects by rater and category
  classif.mat <- matrix(0, nrow = r, ncol = q)
  for (k in 1:q) {
    with.mis <- (t(ratings.mat) == categ[k])
    without.mis <- replace(with.mis, is.na(with.mis), FALSE)
    classif.mat[, k] <- without.mis %*% rep(1, n)
  }
  # calculating conger's kappa coefficient
  ri.vec <- agree.mat %*% rep(1, q)
  sum.q <- (agree.mat * (agree.mat.w - 1)) %*% rep(1, q)
  n2more <- sum(ri.vec >= 2)
  pa <- sum(sum.q[ri.vec >= 2] / ((ri.vec * (ri.vec - 1))[ri.vec >= 2])) / n2more
  ng.vec <- classif.mat %*% rep(1, q)
  ng.inv <- 1 / ng.vec
  pgk.mat <- classif.mat / (ng.vec %*% rep(1, q))
  p.mean.k <- (t(pgk.mat) %*% rep(1, r)) / r
  s2kl.mat <- (t(pgk.mat) %*% pgk.mat - r * p.mean.k %*% t(p.mean.k)) / (r - 1)
  pe <- sum(weights.mat * (p.mean.k %*% t(p.mean.k) - s2kl.mat / r))
  conger.kappa <- (pa - pe) / (1 - pe)
  # calculating variance,stderr & p-value of conger's kappa coefficient
  pe.ivec1 <- rep(0, n)
  pe.ivec2 <- rep(0, n)
  epsi.ig.mat <- 1 - is.na(ratings.mat)
  for (l in 1:q) {
    a.l <- t(p.mean.k) %*% weights.mat[, l]
    l.mis <- (ratings.mat == categ[l])
    delta.ig.mat <- replace(l.mis, is.na(l.mis), FALSE)
    pe.ivec1 <- pe.ivec1 + as.vector(a.l) * (delta.ig.mat %*% ng.inv - epsi.ig.mat %*% (pgk.mat[, l] / ng.vec) + as.vector((t(rep(1, r)) %*% pgk.mat[, l]) / n))
  }
  pe.ivec1 <- r * n * pe.ivec1
  for (l in 1:q) {
    a.l <- (pgk.mat %*% weights.mat[, l]) / ng.vec
    l.mis <- (ratings.mat == categ[l])
    delta.ig.mat <- replace(l.mis, is.na(l.mis), FALSE)
    pe.ivec2 <- pe.ivec2 + (delta.ig.mat %*% a.l - epsi.ig.mat %*% (pgk.mat[, l] * a.l) + as.vector((t(a.l) %*% (ng.vec * pgk.mat[, l])) / n))
  }
  pe.ivec2 <- n * pe.ivec2
  pe.ivec <- (pe.ivec1 - pe.ivec2) / (r * (r - 1))
  den.ivec <- ri.vec * (ri.vec - 1)
  den.ivec <- den.ivec - (den.ivec == 0) # this operation replaces each 0 value with -1 to make the next ratio calculation always possible.
  pa.ivec <- sum.q / den.ivec
  pe.r2 <- pe * (ri.vec >= 2)
  conger.ivec <- (n / n2more) * (pa.ivec - pe.r2) / (1 - pe)
  conger.ivec.x <- conger.ivec - 2 * (1 - conger.kappa) * (pe.ivec - pe) / (1 - pe)
  var.conger <- ((1 - f) / (n * (n - 1))) * sum((conger.ivec.x - conger.kappa)^2)
  stderr <- sqrt(var.conger) # conger's kappa standard error
  p.value <- 2 * (1 - stats::pt(abs(conger.kappa / stderr), n - 1))
  lcb <- conger.kappa - stderr * stats::qt(1 - (1 - conflev) / 2, n - 1) # lower confidence bound
  ucb <- min(1, conger.kappa + stderr * stats::qt(1 - (1 - conflev) / 2, n - 1)) # upper confidence bound
  proportion <- if (abs(sum(weights.mat) - q) > 1e-13) "Weighted proportion" else "Proportion"
  if (print == TRUE) {
    cat("Conger's Kappa Coefficient\n")
    cat("==========================\n")
    cat("Conger's Kappa Coefficient: ", conger.kappa, "\n")
    cat("Standard Error/Subjects:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval/Subjects: (", lcb, ",", ucb, ")\n")
    cat("P-value/Subjects: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      cat("\n")
      if (!is.numeric(weights)) {
        cat("Weights: ", weights, "\n")
        cat("---------------------------\n")
      } else {
        cat("Weights: Custom Weights\n")
        cat("---------------------------\n")
      }
      print(weights.mat)
    }
  }
  return(invisible(c(pa, pe, conger.kappa, stderr, p.value)))
}
##########################################################################################
#
##########################################################################################
#===========================================================================================
#bp.coeff.raw: Brennan-Prediger coefficient (see Brennan & Prediger(1981)) and its standard error for multiple raters when input dataset is a nxr matrix of alphanumeric ratings 
#from n subjects and r raters 
#-------------
#The input data "ratings" is a nxr data frame of raw alphanumeric ratings from n subjects and r raters. Exclude all subjects that are not rated by any rater.
#Brennan,R.L.,and Prediger,D. J. (1981). ``Coefficient Kappa: some uses,misuses,and alternatives." Educational and Psychological Measurement,41,687-699.
#======================================================================================
#' @title Compute the Brennan-Prediger coefficient for several raters from raw ratings
#' @description Computes the Brennan-Prediger coefficient with its standard error, confidence interval and p value, for several raters from their raw ratings.
#' @param ratings n x r data frame or matrix: the rating of each subject (row) by each rater (column), \code{NA} when missing; subjects rated by no rater are left out
#' @param weights \code{"unweighted"} (default), \code{"quadratic"}, \code{"ordinal"}, \code{"linear"}, \code{"radical"}, \code{"ratio"}, \code{"circular"}, \code{"bipolar"}, or a q x q matrix of agreement weights
#' @param conflev confidence level of the confidence interval
#' @param N number of subjects in the population, for the finite population correction; \code{Inf} for none
#' @param print if TRUE, prints the coefficient, its standard error, confidence interval and p value, and the proportion agreement and chance agreement
#' @param categ the categories of the rating scale, such as \code{1:5}; numbers are sorted, text is taken in the order given; when \code{NULL}, the levels of factor ratings, the sorted values of numeric ratings, or text ratings in the order they first appear. q counts these categories, so give the full scale when some categories were never used
#' @return invisible vector of the proportion agreement, the proportion chance agreement, the coefficient, its standard error and its p value
#' @details The ratings are first turned into \eqn{r_{ik}}{r_ik}, the number of raters who put subject i in category k. With \eqn{r_i = \sum_k r_{ik}}{r_i = sum_k r_ik}, \eqn{r^*_{ik} = \sum_l w_{kl} r_{il}}{r*_ik = sum_l w_kl r_il} and \eqn{n'}{n'} the subjects rated by two raters or more, the proportion agreement is \deqn{p_a = \frac{1}{n'} \sum_{i: r_i \ge 2} \sum_k \frac{r_{ik} (r^*_{ik} - 1)}{r_i (r_i - 1)}}{pa = mean over subjects with r_i >= 2 of sum_k r_ik (r*_ik - 1) / (r_i (r_i - 1))}
#' With \eqn{T_w = \sum_k \sum_l w_{kl}}{Tw = sum of the weights}: \deqn{p_e = \frac{T_w}{q^2}}{pe = Tw / q^2}
#' The coefficient is \deqn{\hat{\kappa} = \frac{p_a - p_e}{1 - p_e}}{coefficient = (pa - pe) / (1 - pe)}
#' The variance divides by n - 1; the .table functions for two raters divide by n, as \code{psych::cohen.kappa()} does, so on the same subjects their standard error is \eqn{\sqrt{(n - 1) / n}}{sqrt((n - 1) / n)} times this one.
#' @references Brennan, R. L., & Prediger, D. J. (1981). Coefficient kappa: Some uses, misuses, and alternatives. Educational and Psychological Measurement, 41(3), 687-699.
#' Gwet, K. L. (2014). Handbook of Inter-Rater Reliability: The Definitive Guide to Measuring the Extent of Agreement Among Raters (4th ed.). Advanced Analytics, LLC.
#' @importFrom stats qt pt na.omit
#' @keywords reliability
#' @export
#' @examples
#' ratings <- data.frame(
#'   rater1 = c(1, 2, 1, 3, 2, 1),
#'   rater2 = c(1, 2, 2, 3, 2, 1),
#'   rater3 = c(1, 2, 1, 3, NA, 1)
#' )
#' bp.coeff.raw(ratings = ratings)
#' bp.coeff.raw(ratings = ratings, weights = "quadratic")
bp.coeff.raw <- function(ratings, weights = "unweighted", conflev = 0.95, N = Inf, print = TRUE, categ = NULL) {
  ratings.mat <- as.matrix(ratings)
  # subjects with no rating (NA or empty text) are left out
  rated <- rowSums(!is.na(ratings.mat) & trimws(ratings.mat) != "") > 0
  ratings.mat <- ratings.mat[rated, , drop = FALSE]
  n <- nrow(ratings.mat) # number of subjects
  r <- ncol(ratings.mat) # number of raters
  f <- n / N # final population correction
  # the categories in scale order: categ when given, else the levels of factor ratings,
  # the sorted values of numeric ratings, or text in the order it first appears
  if (is.null(categ)) {
    factor_levels <- unique(unlist(lapply(as.data.frame(ratings), levels)))
    categ.init <- unique(as.vector(ratings.mat))
    if (length(factor_levels) > 0) {
      categ <- factor_levels
    } else if (is.numeric(categ.init)) {
      categ <- sort(as.vector(stats::na.omit(categ.init)))
    } else {
      categ.init <- trim(categ.init) # trim vector elements to remove leading and trailing blanks
      categ <- stats::na.omit(categ.init[nchar(categ.init) > 0])
      if (!identical(weights, "unweighted")) {
        warning("text ratings have no order, so the weights use the categories in the order they first appear; give categ for the order of the scale")
      }
    }
  } else if (is.numeric(categ)) {
    categ <- sort(categ) # the weights use the sorted values
  }
  q <- length(categ)
  # creating the weights matrix
  if (is.character(weights)) {
    if (weights == "quadratic") {
      weights.mat <- quadratic.weights(categ)
    } else if (weights == "ordinal") {
      weights.mat <- ordinal.weights(categ)
    } else if (weights == "linear") {
      weights.mat <- linear.weights(categ)
    } else if (weights == "radical") {
      weights.mat <- radical.weights(categ)
    } else if (weights == "ratio") {
      weights.mat <- ratio.weights(categ)
    } else if (weights == "circular") {
      weights.mat <- circular.weights(categ)
    } else if (weights == "bipolar") {
      weights.mat <- bipolar.weights(categ)
    } else {
      weights.mat <- identity.weights(categ)
    }
  } else {
    weights.mat <- as.matrix(weights)
  }
  # creating the nxq agreement matrix representing the distribution of raters by subjects and category
  agree.mat <- matrix(0, nrow = n, ncol = q)
  if (is.character(ratings.mat)) ratings.mat <- trim(ratings.mat)
  for (k in 1:q) {
    k.mis <- (ratings.mat == categ[k])
    in.categ.k <- replace(k.mis, is.na(k.mis), FALSE)
    agree.mat[, k] <- in.categ.k %*% rep(1, r)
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
  # calculating variance,stderr & p-value of Brennan-Prediger coefficient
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
    cat("B-P coefficient:", bp.coeff, "\n")
    cat("Standard Error/Subjects:", stderr, "\n")
    cat(conflev * 100, "% Confidence Interval/Subjects: (", lcb, ",", ucb, ")\n")
    cat("P-value/Subjects: ", p.value, "\n")
    cat(proportion, "agreement:", pa, "\n")
    cat(proportion, "chance agreement:", pe, "\n")
    if (!(is.character(weights) && weights == "unweighted")) {
      if (!is.numeric(weights)) {
        cat("\n")
        cat("Weights: ", weights, "\n")
        cat("---------------------------\n")
      } else {
        cat("Weights: Custom Weights\n")
        cat("---------------------------\n")
      }
      print(weights.mat)
    }
  }
  return(invisible(c(pa, pe, bp.coeff, stderr, p.value)))
}
