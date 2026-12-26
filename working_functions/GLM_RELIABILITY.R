##########################################################################################
# PLOT MTMM
##########################################################################################
#' @title Plot a multitrait-multimethod matrix
#' @description Plots a multitrait-multimethod (MTMM) matrix, with the alphas of the scales on the diagonal, their correlations in the other cells and each cell colored by its type.
#' @param df data frame in long format, with one row per subject and method and the item columns of every trait
#' @param key named list of the item columns of each trait, such as \code{list(t1 = c("x1", "x2", "x3"), t2 = c("x4", "x5", "x6"))}
#' @param method name of the column that holds the method of each row
#' @param subject name of the column that identifies the subject, used to align the scores of the methods
#' @param title text added to the plot title
#' @details The matrix is the one of Campbell and Fiske (1959). For each trait and method, a subject's scale score is the
#'   mean of the trait's items, leaving out missing answers. The diagonal holds Cronbach's alpha of the items, from
#'   \code{\link{compute_raw_alpha}},
#'   \deqn{\alpha = \frac{k}{k - 1} \left( 1 - \frac{\sum \mathrm{diag}(\Sigma)}{\sum \Sigma} \right)}{alpha = k / (k - 1) * (1 - sum(diag(S)) / sum(S))}
#'   where \eqn{k} is the number of items and \eqn{\Sigma}{S} their covariance matrix, from pairwise complete
#'   observations. The other cells hold the Pearson correlations of the scale scores, each from the pairs without a
#'   missing score. Each cell has one of four types:
#'   \describe{
#'     \item{monotrait-monomethod (reliability)}{same trait, same method: Cronbach's alpha}
#'     \item{monotrait-heteromethod (validity)}{same trait, different methods: convergent validity}
#'     \item{heterotrait-monomethod}{different traits, same method: discriminant validity within a method}
#'     \item{heterotrait-heteromethod}{different traits, different methods: discriminant validity across methods}
#'   }
#' @return ggplot object with one panel per pair of methods, the traits as rows and columns, and the type of each cell as its fill
#' @references Campbell, D. T., & Fiske, D. W. (1959). Convergent and discriminant validation by the multitrait-multimethod matrix. Psychological Bulletin, 56(2), 81-105. \doi{10.1037/h0046016}
#' @importFrom stats cor
#' @importFrom reshape2 melt
#' @importFrom ggplot2 ggplot geom_tile aes geom_text facet_grid labs theme_bw theme element_rect element_blank element_line element_text scale_fill_brewer
#' @keywords reliability
#' @export
#' @examples
#' set.seed(12345)
#' population_model <- "t1=~x1+.9*x2+.9*x3
#'                      t2=~x4+.9*x5+.9*x6
#'                      t3=~x7+.9*x8+.9*x9"
#' model_data <- lavaan::simulateData(
#'   model = population_model,
#'   sample.nobs = 1000
#' )
#' model_data <- model_data[sample(x = 1:1000, size = 1000, replace = TRUE), ]
#' model_data <- rbind(model_data, model_data, model_data)
#' model_data$method <- rep(x = c("m1", "m2", "m3"), each = 1000)
#' model_data$id <- rep(x = 1:1000, times = 3)
#' key <- list(
#'   t1 = paste0("x", 1:3),
#'   t2 = paste0("x", 4:6),
#'   t3 = paste0("x", 7:9)
#' )
#' plot_mtmm(df = model_data, key = key, method = "method", subject = "id")
plot_mtmm <- function(df, key, method, subject, title = "") {
  trait_x <- trait_y <- type <- value <- NULL
  trait <- data.frame(subject = df[, subject])
  alpha_result <- list()
  for (z in unique(df[, method])) {
    for (i in names(key)) {
      trait[, paste0(i, ".", z)] <- rowMeans(df[df[, method] %in% z, key[[i]]], na.rm = TRUE)
      alpha_result[[paste0(i, ".", z)]] <- compute_raw_alpha(df = df[df[, method] %in% z, key[[i]]])
    }
  }
  alphas <- data.frame(scale = names(unlist(alpha_result)), rel = unlist(alpha_result))
  cors <- stats::cor(trait[2:length(trait)], use = "pairwise")
  corm <- reshape2::melt(cors, varnames = c("var1", "var2"))
  corm <- corm[corm[, "var1"] != corm[, "var2"], ]
  rel <- alphas
  names(rel) <- c("var1", "value")
  rel$var2 <- rel$var1
  rel <- rel[which(rel$var1 %in% colnames(cors)), c("var1", "var2", "value")]
  corm <- rbind(corm, rel)
  corm[, c("trait_x", "method_x")] <- str_split_fixed(string = corm$var1, pattern = "\\.", n = 2)
  corm[, c("trait_y", "method_y")] <- str_split_fixed(string = corm$var2, pattern = "\\.", n = 2)
  corm[, c("var1.s", "var2.s")] <- t(apply(corm[, c("var1", "var2")], 1, sort))
  corm[which(corm[, "trait_x"] == corm[, "trait_y"] & corm[, "method_x"] != corm[, "method_y"]), "type"] <- "monotrait-heteromethod (validity)"
  corm[which(corm[, "trait_x"] != corm[, "trait_y"] & corm[, "method_x"] == corm[, "method_y"]), "type"] <- "heterotrait-monomethod"
  corm[which(corm[, "trait_x"] != corm[, "trait_y"] & corm[, "method_x"] != corm[, "method_y"]), "type"] <- "heterotrait-heteromethod"
  corm[which(corm[, "trait_x"] == corm[, "trait_y"] & corm[, "method_x"] == corm[, "method_y"]), "type"] <- "monotrait-monomethod (reliability)"
  corm$trait_x <- factor(corm$trait_x)
  corm$method_x <- factor(corm$method_x)
  corm$trait_y <- factor(corm$trait_y, levels = rev(levels(corm$trait_x)))
  corm$method_y <- factor(corm$method_y, levels = levels(corm$method_x))
  corm <- corm[order(corm$method_x, corm$trait_x), ]
  corm <- corm[!duplicated(corm[, c("var1.s", "var2.s")]), ]
  plot <- ggplot2::ggplot(data = corm) +
    ggplot2::geom_tile(ggplot2::aes(x = trait_x, y = trait_y, fill = type), linewidth = 5) +
    ggplot2::geom_text(ggplot2::aes(x = trait_x, y = trait_y, label = str_replace(string = round(value, 2), pattern = "0\\.", replacement = "."))) +
    ggplot2::facet_grid(method_y ~ method_x) +
    ggplot2::labs(x = "", y = "", title = paste("Multitrait Multimethod Matrix", title)) +
    ggplot2::theme_bw(base_size = 10) +
    ggplot2::theme(
      panel.background = ggplot2::element_rect(colour = NA),
      panel.grid.minor = ggplot2::element_blank(),
      axis.line = ggplot2::element_line(),
      strip.background = ggplot2::element_blank(),
      panel.grid = ggplot2::element_blank(),
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1),
      legend.title = ggplot2::element_blank()
    ) +
    ggplot2::scale_fill_brewer("type")
  return(plot)
}
##########################################################################################
# KEY TO CFA MODEL
##########################################################################################
#' @title Convert a key list to a lavaan CFA model string
#' @description Converts the named list key format used by
#'   \code{\link{report_alpha}} into a lavaan model syntax string suitable for
#'   passing directly to \code{lavaan::cfa()}. Each list element becomes one
#'   factor definition line of the form \code{factorname =~ item1+item2+...}.
#' @param key A named list where each name is a factor (trait) label and each
#'   element is a character vector of item column names belonging to that
#'   factor, e.g. \code{list(f1 = c("x1","x2","x3"), f2 = c("x4","x5","x6"))}.
#' @return A single character string containing the full lavaan model
#'   specification with one factor definition per line.
#' @keywords reliability
#' @export
#' @examples
#' set.seed(12345)
#' population_model <- "t1=~x1+.5*x2+.5*x3
#'                      t2=~x4+.5*x5+.5*x6
#'                      t3=~x7+.5*x8+.5*x9"
#' model_data <- lavaan::simulateData(population_model, sample.nobs = 1000)
#' key <- list(
#'   f1 = paste0("x", 1:3),
#'   f2 = paste0("x", 4:6),
#'   f3 = paste0("x", 7:9)
#' )
#' model <- key_to_cfa_model(key)
#' fit <- lavaan::cfa(model, model_data)
key_to_cfa_model <- function(key) {
  model <- c()
  for (i in names(key)) {
    model <- c(model, c(i, "=~", paste0(key[[i]], collapse = "+"), "\n"))
  }
  model <- (gsub(",", "", toString(model)))
  # model<-make.names(stringi::stri_trans_general(model,"latin"))
  return(model)
}
##########################################################################################
# ALPHA
##########################################################################################
#' @title Cronbach's alpha (raw)
#' @description Computes Cronbach's alpha directly from the covariance matrix
#'   of a unidimensional set of items using the formula
#'   \eqn{\alpha = \frac{k}{k-1}\left(1 - \frac{\sum\text{diag}(\Sigma)}{\sum\Sigma}\right)},
#'   where \eqn{k} is the number of items and \eqn{\Sigma} is the covariance
#'   matrix. Pairwise complete observations are used so that missing data on
#'   individual items does not discard entire rows.
#' @param df A data frame whose columns are the items of a single scale. All
#'   columns must be numeric.
#' @return A single numeric value: Cronbach's alpha for the scale. Values above
#'   0.70 are generally considered acceptable for research purposes.
#' @importFrom stats cov
#' @keywords reliability
#' @export
#' @examples
#' set.seed(12345)
#' df <- data.frame(matrix(.5, ncol = 6, nrow = 6))
#' correlation_matrix <- as.matrix(df)
#' diag(correlation_matrix) <- 1
#' df <- round(
#'   generate_correlation_matrix(correlation_matrix, nrows = 1000),
#'   0
#' ) + 5
#' psych::alpha(df)
#' compute_raw_alpha(df = df)
compute_raw_alpha <- function(df) {
  covariance_matrix <- stats::cov(df, use = "pairwise.complete.obs")
  # if(sapply(df,max)==1 && sapply(df,min)==0) {
  #   tetrachoric<-psych::tetrachoric(df,smooth=FALSE,global=FALSE,na.rm=TRUE,delete=TRUE)$rho
  #   standard_deviation<-as.numeric(sapply(df,sd,na.rm=TRUE))
  #   standard_deviation_matrix<-standard_deviation %*% t(standard_deviation)
  #   covariance_matrix<-standard_deviation_matrix*tetrachoric
  # }
  diagonal <- diag(covariance_matrix)
  numerator <- sum(as.numeric(diag(covariance_matrix)))
  denominator <- sum(reshape2::melt(covariance_matrix)$value)
  result <- length(df) / ((length(df) - 1)) * (1 - (numerator / denominator))
  return(result)
}
##########################################################################################
# ALPHA DIAGNOSTICS
##########################################################################################
#' @title Compute item-total correlations and alpha if item removed
#' @description Computes, for each item of a scale, Cronbach's alpha without the item and its correlations with the total score, as \code{psych::alpha()} does.
#' @details Missing answers are handled as in \code{psych::alpha()}, so the results agree with it with and without missing data.
#' The uncorrected item-total correlation of item \eqn{i} is the Pearson correlation, on pairwise complete cases, between the item and the mean of the answered items of each respondent:
#' \deqn{r_{i} = \mathrm{cor}\left(x_{i}, \frac{1}{k_{p}} \sum_{j} x_{j}\right)}
#' where \eqn{k_{p}} is the number of items respondent \eqn{p} answered. With no missing answers, it equals the correlation with the sum score.
#' The corrected item-total correlation (r drop) comes from the covariance matrix \eqn{C} of the items, computed on pairwise complete cases:
#' \deqn{r_{drop,i} = \frac{\sum_{j \neq i} C_{ij}}{\sqrt{C_{ii} \sum_{j \neq i} \sum_{l \neq i} C_{jl}}}}
#' that is, the correlation of item \eqn{i} with the sum of the other items. Alpha if item removed is \code{\link{compute_raw_alpha}} on the other items.
#' Alpha needs at least two items, so on a two-item scale alpha if item removed is \code{NA}; \code{psych::alpha()} reports the covariance of the two items divided by the variance of the remaining item there instead.
#' @param df data frame whose columns are the numeric items of one scale
#' @return data frame with one row per item and the columns \code{item}, \code{alpha.if.item.removed}, \code{item.total.correlation} (uncorrected) and \code{item.total.correlation.r.drop} (corrected; values below .30 often point to a problem item)
#' @importFrom stats cor cov
#' @keywords reliability
#' @export
#' @examples
#' set.seed(12345)
#' df <- data.frame(matrix(.5, ncol = 6, nrow = 6))
#' correlation_matrix <- as.matrix(df)
#' diag(correlation_matrix) <- 1
#' df <- round(
#'   generate_correlation_matrix(
#'     correlation_matrix = correlation_matrix,
#'     nrows = 1000
#'   ),
#'   0
#' ) + 5
#' psych::alpha(df)
#' compute_alpha_diagnostics(df = df)
compute_alpha_diagnostics <- function(df) {
  covariance_matrix <- stats::cov(df, use = "pairwise.complete.obs")
  total <- rowMeans(df, na.rm = TRUE)
  alpha_if_removed <- item_total <- item_total_drop <- c()
  for (i in seq_len(length(df))) {
    # one item left has no alpha; drop = FALSE keeps the other items a data frame
    alpha_if_removed[i] <- if (length(df) > 2) compute_raw_alpha(df = df[, -i, drop = FALSE]) else NA_real_
    item_total[i] <- stats::cor(total, df[[i]], use = "pairwise.complete.obs")
    covariance_rest <- sum(covariance_matrix[, i]) - covariance_matrix[i, i]
    variance_rest <- sum(covariance_matrix[-i, -i])
    item_total_drop[i] <- covariance_rest / sqrt(covariance_matrix[i, i] * variance_rest)
  }
  result <- data.frame(
    item = names(df),
    alpha.if.item.removed = alpha_if_removed,
    item.total.correlation = item_total,
    item.total.correlation.r.drop = item_total_drop,
    row.names = names(df)
  )
  return(result)
}
##########################################################################################
# MEAN SD
##########################################################################################
#' @title Mean and SD of scale scores
#' @description Computes the mean and standard deviation of respondent scale
#'   scores. When \code{divisor} is \code{NULL} the scale score is the row
#'   mean across items. When \code{divisor} is supplied the scale score is the
#'   row sum divided by \code{divisor}, which is useful when scores need to be
#'   expressed on a custom metric (e.g. dividing a sum score by the maximum
#'   possible score to obtain a proportion).
#' @inheritParams compute_raw_alpha
#' @param divisor Numeric scalar used to divide the row sum before computing
#'   the mean and SD. When \code{NULL} (default) row means are used instead.
#' @return A one-row data frame with columns \code{MEAN} and \code{SD}
#'   containing the mean and standard deviation of the scale scores across
#'   respondents.
#' @keywords reliability
#' @export
#' @examples
#' set.seed(12345)
#' df <- data.frame(matrix(.5, ncol = 6, nrow = 6))
#' correlation_matrix <- as.matrix(df)
#' diag(correlation_matrix) <- 1
#' df <- round(
#'   generate_correlation_matrix(correlation_matrix, nrows = 1000),
#'   0
#' ) + 5
#' compute_mean_sd_alpha(df)
#' compute_mean_sd_alpha(df, divisor = 100)
compute_mean_sd_alpha <- function(df, divisor = NULL) {
  if (is.null(divisor)) {
    result <- data.frame(
      MEAN = mean(rowMeans(df, na.rm = TRUE), na.rm = TRUE),
      SD = stats::sd(rowMeans(df, na.rm = TRUE), na.rm = TRUE)
    )
  } else {
    result <- data.frame(
      Mean = mean(rowSums(df, na.rm = TRUE) / divisor, na.rm = TRUE),
      SD = stats::sd(rowSums(df, na.rm = TRUE) / divisor, na.rm = TRUE)
    )
  }
  return(result)
}
##########################################################################################
# ALPHA OUTPUT
##########################################################################################
#' @title Report Cronbach's alpha for one or more scales
#' @description Computes Cronbach's alpha and item statistics for one or more scales with \code{psych::alpha()}.
#' @details Cronbach's alpha of \eqn{k} items with covariance matrix \eqn{C} is
#'   \deqn{\alpha = \frac{k}{k - 1}\left(1 - \frac{\mathrm{tr}(C)}{\sum_{j}\sum_{l} C_{jl}}\right)}
#'   Items can be reversed with \code{psych::reverse.code()} first. With \code{n.iter > 1} in \code{...},
#'   \code{psych::alpha()} draws \code{n.iter} bootstrap samples, and the total statistics get the 2.5th,
#'   50th and 97.5th percentiles of their alphas: a 95\% percentile interval and its median.
#'   Scales with fewer than two items are skipped. The Kaiser criterion is the number of eigenvalues
#'   of the item correlation matrix above 1. Each scale is classified by its alpha after George and
#'   Mallery (2003): Excellent .90 or more, Good .80 to .90, Acceptable .70 to .80, Questionable .60 to
#'   .70, Poor .50 to .60 and Unacceptable below .50; an alpha on a boundary gets the higher class. In
#'   the workbook, red marks alphas below .70, the lowest Acceptable alpha, and, on the if dropped
#'   sheet, an alpha without the item that is higher than the alpha of the scale.
#' @param df data frame with the item columns
#' @param key named list of scales, each a character vector of item column names, such as
#'   \code{list(f1 = c("X1", "X2", "X3"))}; \code{NULL} makes all columns one scale named \code{"dimension"}
#' @param questions named list like \code{key} with the question text of each item, added to the item
#'   names in the output; \code{NULL} uses the column names only
#' @param reverse named list like \code{key} with 1 (keep) or -1 (reverse) for each item, passed to
#'   \code{psych::reverse.code()}; \code{NULL} reverses no item
#' @param mini lowest possible rating, used to reverse items; \code{NULL} uses the lowest rating each
#'   item has in the data
#' @param maxi highest possible rating, used to reverse items; \code{NULL} uses the highest rating each
#'   item has in the data
#' @param file output filename, without extension, of a workbook with the sheets total statistics,
#'   bootstrap (with \code{n.iter > 1}), item statistics, if dropped and call; \code{NULL} writes no file
#' @param ... arguments passed to \code{psych::alpha()}, such as \code{cumulative}, \code{n.iter} (the
#'   number of bootstrap samples) or \code{check.keys}
#' @return list of \code{result_total} (the statistics, Kaiser criterion and alpha class of each
#'   scale, with the bootstrap percentiles when \code{n.iter > 1}), \code{result_boot} (the statistics
#'   of each bootstrap sample, one row per sample; empty without \code{n.iter > 1}),
#'   \code{result_item_statistics} (the statistics and answer frequencies of each item) and
#'   \code{result_dropped} (the scale statistics with each item left out)
#' @importFrom psych reverse.code
#' @importFrom plyr rbind.fill
#' @importFrom stats cor
#' @importFrom utils txtProgressBar setTxtProgressBar
#' @importFrom openxlsx createWorkbook saveWorkbook conditionalFormatting createStyle int2col
#' @references
#' George, D., & Mallery, P. (2003). SPSS for Windows step by step: A simple guide and reference. 11.0 update (4th ed.). Allyn & Bacon.
#' @keywords reliability
#' @export
#' @examples
#' # psych::alpha bootstraps (n.iter) with parallel::mclapply, which
#' # set.seed() alone cannot make reproducible; on a single core the
#' # results depend only on the seed
#' op <- options(mc.cores = 1)
#' set.seed(12345)
#' df <- data.frame(matrix(.5, ncol = 6, nrow = 6))
#' correlation_matrix <- as.matrix(df)
#' diag(correlation_matrix) <- 1
#' df <- round(
#'   generate_correlation_matrix(
#'     correlation_matrix = correlation_matrix,
#'     nrows = 1000
#'   ),
#'   0
#' ) + 5
#' key <- list(
#'   f1 = c("X1", "X2", "X3"),
#'   f2 = c("X4", "X5", "X6")
#' )
#' reverse <- list(
#'   f1 = c(1, 1, 1),
#'   f2 = c(1, 1, 1)
#' )
#' report_alpha(df = df, key = key, cumulative = TRUE, n.iter = 1)
#' report_alpha(
#'   df = df,
#'   key = key,
#'   reverse = reverse,
#'   check.keys = FALSE,
#'   n.iter = 2
#' )
#' report_alpha(
#'   df = df, key = key, check.keys = FALSE, n.iter = 2,
#'   file = file.path(tempdir(), "alpha")
#' )
#' options(op)
report_alpha <- function(df, key = NULL, questions = NULL, reverse = NULL, mini = NULL, maxi = NULL, file = NULL, ...) {
  # the classes of George and Mallery (2003), the bounds of alpha_criterion below
  alpha_bands <- c(
    "\n\n.90 or more: Excellent (however check for multicollinearity problems)",
    "\n\n.80 to .90: Good",
    "\n\n.70 to .80: Acceptable",
    "\n\n.60 to .70: Questionable",
    "\n\n.50 to .60: Poor",
    "\n\nbelow .50: Unacceptable",
    "\n\nan alpha on a boundary gets the higher class (George & Mallery, 2003)"
  )
  comment <- list(
    raw_alpha = toString(c(
      "Cronbach's alpha",
      "\n\nalpha based on covariances",
      "\n\nLambda 3=(n)/(n-1)(1-tr(Vx)/(Vx) = (n)/(n-1)(Vx-tr(Vx)/Vx=alpha",
      "\n\nred when below .70, the lowest Acceptable alpha",
      alpha_bands
    )),
    std_alpha = "standardized alpha based on correlations",
    "g6(smc)" = toString(c(
      "Guttman's Lambda 6 reliability",
      "\nsquared multiple correlation",
      "\n\nconsiders the amount of variance in each item that can be accounted for the linear regression of all of the other items",
      "\n\nfrom the correlation matrix R: lambda 6 = 1 - sum(1 - smc) / sum(R)",
      "\n\nif equal item loadings alpha>G6",
      "\nif unequal item loadings alpha<G6",
      "\nif there is a general factor alpha<G6"
    )),
    average_r = "average interitem correlation",
    median_r = "median interitem correlation",
    "s/n" = toString(c(
      "signal to noise ratio",
      "\n\nindex of the quality of the test that is linear with the number of items and the average correlation",
      "\n\n s/n = n r/(1-r)"
    )),
    ase = "alpha standard error",
    var_r = "variance of the interitem correlations",
    dimension = "name of the scale",
    items = "number of items in the scale",
    question = "item, followed by its question when questions is given",
    goodfit = "fit of a one-factor model to the off-diagonal correlations (psych's Goodfit; 1 is a perfect fit)",
    mean = toString(c(
      "for total statistics:",
      "\nmean of the scale formed by averaging or summing the items (depending upon the cumulative option)",
      "\n\nfor item statistics:",
      "\nmean of each item"
    )),
    sd = toString(c(
      "for total statistics:",
      "\nstandard deviation of the scale scores (of the mean scores, or of the sum scores when cumulative = TRUE)",
      "\n\nfor item statistics:",
      "\nstandard deviation of each item"
    )),
    alpha_drop = "A data frame with all of the above for the case of each item being removed one by one.",
    n = "number of answers to the item",
    raw_r = "correlation of each item with the total score, not corrected for item overlap",
    std_r = "correlation of each item with the total score (not corrected for item overlap) if the items were all standardized",
    r_cor = "item whole correlation corrected for item overlap and scale reliability",
    r_drop = "item whole correlation for this item against the scale without this item",
    scores = toString(c(
      "scores are by default the average response for all items that a participant took",
      "\nIf cumulative=TRUE, then these are sum scores."
    )),
    "boot_ci_2_5%" = "lower bound of the 95% bootstrap interval of alpha: the 2.5th percentile of the bootstrap alphas",
    "boot_ci_50%" = "median of the bootstrap alphas (the 50th percentile, not an interval bound)",
    "boot_ci_97_5%" = "upper bound of the 95% bootstrap interval of alpha: the 97.5th percentile of the bootstrap alphas",
    miss = "proportion of respondents who skipped the item",
    # psych names this column of alpha.drop "alpha se", and ase in the total statistics
    "alpha se" = "alpha standard error",
    med_r = "median interitem correlation",
    unidim = "index of unidimensionality",
    kaiser_criterion = "number of eigenvalues > 1",
    alpha_criterion = toString(c("class of raw_alpha", alpha_bands))
  )
  if (is.null(key)) {
    key <- list(dimension = names(df))
  }
  call_arguments <- match.call()
  call_string <- data.frame(call = gsub(" ", "", gsub("\"", " ", gsub(", ,", ",", toString(unlist(deparse(call_arguments)))))))
  pb <- utils::txtProgressBar(min = 0, max = length(key), style = 3)
  result_total <- result_boot <- result_item_statistics <- result_dropped <- data.frame()
  response_columns <- c()
  counter <- 1
  for (sc in names(key)) {
    counter <- counter + 1
    utils::setTxtProgressBar(pb, counter)
    if (length(key[[sc]]) < 2) next
    temp <- df[, key[[sc]]]
    if (!is.null(reverse)) {
      temp <- data.frame(psych::reverse.code(keys = reverse[[sc]], items = df[, key[[sc]]], mini = rep(mini, length(reverse[[sc]])), maxi = rep(maxi, length(reverse[[sc]]))), check.names = FALSE)
    }
    result <- psych::alpha(temp, ...)
    eigenvalues <- NA
    try({
      eigenvalues <- eigen(stats::cor(temp, use = "pairwise.complete.obs"))$values
    })
    kaiser_criterion <- length(eigenvalues[eigenvalues > 1])
    if (!is.null(result$boot.ci)) {
      boot_ci <- data.frame(t(result$boot.ci), check.names = FALSE)
      result_total_df <- data.frame(
        dimension = sc,
        items = result$nvar,
        kaiser_criterion = kaiser_criterion,
        result$total,
        boot_ci = boot_ci,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
      result_boot_df <- data.frame(
        dimension = sc,
        items = result$nvar,
        kaiser_criterion = kaiser_criterion,
        result$boot,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
    } else {
      result_total_df <- data.frame(
        dimension = sc,
        items = result$nvar,
        kaiser_criterion = kaiser_criterion,
        result$total,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
    }
    result_total <- plyr::rbind.fill(result_total, result_total_df)
    if (!is.null(result$boot.ci)) {
      result_boot <- plyr::rbind.fill(result_boot, result_boot_df)
    }
    if (is.null(questions)) {
      question <- row.names(result$alpha.drop)
    } else {
      question <- paste(row.names(result$alpha.drop), questions[[sc]])
    }
    result_item_statistics <- plyr::rbind.fill(
      result_item_statistics,
      data.frame(
        dimension = sc,
        question = question,
        scale_alpha = as.numeric(result$total[1]),
        result$item.stats,
        result$response.freq,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
    )
    response_columns <- union(response_columns, setdiff(colnames(result$response.freq), "miss"))
    result_dropped <- plyr::rbind.fill(
      result_dropped,
      data.frame(
        dimension = sc,
        question = question,
        scale_alpha = as.numeric(result$total[1]),
        result$alpha.drop,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
    )
  }
  close(pb)
  names(result_total) <- gsub(".", "_", tolower(names(result_total)), fixed = TRUE)
  if (!is.null(result$boot.ci)) {
    names(result_boot) <- gsub(".", "_", tolower(names(result_boot)), fixed = TRUE)
  }
  names(result_item_statistics) <- gsub(".", "_", tolower(names(result_item_statistics)), fixed = TRUE)
  names(result_dropped) <- gsub(".", "_", tolower(names(result_dropped)), fixed = TRUE)
  # George and Mallery (2003); an alpha on a boundary gets the higher class
  result_total$alpha_criterion <- as.character(cut(result_total$raw_alpha,
    breaks = c(-Inf, .5, .6, .7, .8, .9, Inf),
    labels = c("Unacceptable", "Poor", "Questionable", "Acceptable", "Good", "Excellent"),
    right = FALSE
  ))

  # red: below Acceptable
  raw_alpha_critical_value <- "<0.70"
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(df = result_total, workbook = wb, sheet = "total statistics", critical = list(raw_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment)
    if (!is.null(result$boot.ci)) {
      # psych stores Q in the ase column of the bootstrap samples, not a standard error
      comment_boot <- comment
      comment_boot$ase <- "Q of psych::alpha() for this bootstrap sample, not a standard error: the standard error of alpha is sqrt(Q / n)"
      excel_critical_value(df = result_boot, workbook = wb, sheet = "bootstrap", title = "One row per bootstrap sample: the statistics of each scale in each of the n.iter bootstrap samples", critical = list(raw_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment_boot)
    }
    comment_items <- comment
    comment_items$scale_alpha <- "alpha of the whole scale; red when below .70"
    for (v in response_columns) {
      comment_items[[v]] <- paste("proportion of the answers to the item that were", v)
    }
    excel_critical_value(df = result_item_statistics, workbook = wb, sheet = "item statistics", critical = list(scale_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment_items)
    # on the if dropped sheet raw_alpha is the alpha without the item: red when it is higher than the scale's alpha
    comment_dropped <- comment
    comment_dropped$raw_alpha <- "alpha of the scale without this item; red when it is higher than scale_alpha, so removing the item would raise alpha"
    comment_dropped$scale_alpha <- "alpha of the whole scale; red when below .70"
    comment_dropped$std_alpha <- "standardized alpha of the scale without this item"
    comment_dropped$"g6(smc)" <- "Guttman's lambda 6 of the scale without this item"
    comment_dropped$average_r <- "average interitem correlation of the scale without this item"
    comment_dropped$"s/n" <- "signal to noise ratio of the scale without this item"
    comment_dropped$"alpha se" <- "standard error of alpha of the scale without this item"
    comment_dropped$var_r <- "variance of the interitem correlations of the scale without this item"
    comment_dropped$med_r <- "median interitem correlation of the scale without this item"
    excel_critical_value(df = result_dropped, workbook = wb, sheet = "if dropped", critical = list(scale_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment_dropped)
    # + 1: the first column holds the row names and the first row the header
    raw_alpha_column <- which(names(result_dropped) == "raw_alpha") + 1
    scale_alpha_column <- which(names(result_dropped) == "scale_alpha") + 1
    alpha_rise_style <- openxlsx::createStyle(bgFill = "red", numFmt = "#0.00")
    for (r in which(!is.na(result_dropped$raw_alpha) & !is.na(result_dropped$scale_alpha)) + 1) {
      rule <- paste0(openxlsx::int2col(raw_alpha_column), r, ">", openxlsx::int2col(scale_alpha_column), r)
      openxlsx::conditionalFormatting(wb, sheet = "if dropped", cols = raw_alpha_column, rows = r, type = "expression", rule = rule, style = alpha_rise_style)
    }
    excel_critical_value(df = call_string, workbook = wb, sheet = "call", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  result <- list(result_total = result_total, result_boot = result_boot, result_item_statistics = result_item_statistics, result_dropped = result_dropped)
  return(result)
}
##########################################################################################
# EXTRACT COMPONENTS
##########################################################################################
#' @title Extract and plot variance components from a mixed model
#' @description Extracts variance components from a mixed linear model fitted
#'   with \code{mixlm::lm()} and computes each component's percentage
#'   contribution to total variance. Results are returned as both a summary
#'   data frame and a horizontal bar chart, making it easy to identify which
#'   sources of variance (e.g. person, item, time, interactions) dominate the
#'   measurement design.
#' @param model A mixed model object returned by \code{mixlm::lm()}. The model
#'   must include random effects specified with \code{r()} so that variance
#'   components are available via \code{mixlm::Anova()}.
#' @param title Character string used as the plot title. Default is \code{""}.
#' @return A named list with two elements:
#'   \describe{
#'     \item{components}{A data frame with one row per variance component
#'       containing columns \code{component} (effect name), \code{VC}
#'       (estimated variance component), and \code{vc_percent} (percentage of
#'       total absolute variance explained by that component).}
#'     \item{plot}{A \code{ggplot} horizontal bar chart displaying
#'       \code{vc_percent} for each component, with a line and points
#'       overlaid to show the profile across components.}
#'   }
#' @import ggplot2
#' @keywords reliability
#' @export
#' @examples
#' design <- expand.grid(time = 1:3, item = 1:3, person = 1:10)
#' design <- change_data_type(design, type = "factor")
#' design$response <- rowSums(
#'   change_data_type(design[, 1:2], type = "numeric")
#' ) + rnorm(90, 0, 0.1)
#' model <- mixlm::lm(
#'   response ~ r(time) * r(person) + r(item) * r(person) + r(time) * r(item),
#'   data = design
#' )
#' extract_components(model)
extract_components <- function(model, title = "") {
  vc_percent <- NULL
  res <- mixlm::Anova(model, type = "III")
  name_components <- row.names(res$anova)
  components <- data.frame(
    component = name_components,
    VC = res$var.comps,
    vc_percent = abs(res$var.comps) / sum(abs(res$var.comps), na.rm = TRUE) * 100
  )
  component <- components
  components$component <- factor(as.character(components$component),
    levels = as.character(components$component)
  )
  component_plot <- ggplot(components, aes(x = component, y = vc_percent)) +
    geom_bar(stat = "identity") +
    geom_line(group = 1, color = "gray25") +
    geom_point(size = 5, color = "gray25") +
    labs(title = title, x = "components", y = "Explained variance (%)") +
    coord_flip() +
    theme_bw()
  result <- list(components = component, plot = component_plot)
  return(result)
}
##########################################################################################
# SHROUT RELIABILITY
##########################################################################################
#' @title Compute multilevel reliability coefficients
#' @description Computes the between-person and within-person reliability coefficients of Cranford et al. (2006) and Shrout and Lane (2012) from the variance components of a design in which each person answers the same items at several time points.
#' @param sperson variance component of person
#' @param spersonitem variance component of person by item
#' @param stime variance component of time
#' @param spersontime variance component of person by time
#' @param serror variance component of the error (the residual)
#' @param m number of items averaged, at least 1
#' @param k number of time points averaged, at least 1
#' @return data frame with one row for each of r1f, r1r, rkf, rkr and rc, and the columns \code{measure}, \code{result} and \code{description}
#' @details With the variance components of person \eqn{\sigma^2_P}, time \eqn{\sigma^2_T}, person by item \eqn{\sigma^2_{PI}}, person by time \eqn{\sigma^2_{PT}} and error \eqn{\sigma^2_E}, \eqn{m} items and \eqn{k} time points, the coefficients are
#' \deqn{r_{1f} = \frac{\sigma^2_P + \sigma^2_{PI}/m}{\sigma^2_P + \sigma^2_{PI}/m + \sigma^2_E/m}}
#' \deqn{r_{1r} = \frac{\sigma^2_P + \sigma^2_{PI}/m}{\sigma^2_P + \sigma^2_{PI}/m + \sigma^2_T + \sigma^2_{PT} + \sigma^2_E/m}}
#' \deqn{r_{kf} = \frac{\sigma^2_P + \sigma^2_{PI}/m}{\sigma^2_P + \sigma^2_{PI}/m + \sigma^2_E/(km)}}
#' \deqn{r_{kr} = \frac{\sigma^2_P + \sigma^2_{PI}/m}{\sigma^2_P + \sigma^2_{PI}/m + \sigma^2_T/k + \sigma^2_{PT}/k + \sigma^2_E/(km)}}
#' \deqn{r_c = \frac{\sigma^2_{PT}}{\sigma^2_{PT} + \sigma^2_E/m}}
#' \describe{
#'   \item{r1f}{between-person reliability of the m-item average at one fixed time point}
#'   \item{r1r}{between-person reliability of the m-item average at one random time point}
#'   \item{rkf}{between-person reliability of the average over m items and k fixed time points}
#'   \item{rkr}{between-person reliability of the average over m items and k random time points}
#'   \item{rc}{within-person reliability of change over time}
#' }
#' Fixed time points are the same for everyone, so the effects of time are not error. Random time points are a sample of possible ones, as when people are measured on different days, so the variance of time and of person by time is error. The items are fixed in all five, so the person by item variance is never error: r1f, r1r, rkf and rkr count it as true variance, and rc, which looks at change within persons, leaves it out.
#'
#' Take the components from \code{\link{extract_components}} on a \code{mixlm::lm()} model with all six effects: person, item, time and their three two-way interactions, as in the example. The three-way interaction is the error. When each person answers every item at every time point, rkf, r1r, rkr and rc then equal RkF, R1R, RkR and Rc of \code{psych::multilevel.reliability()}, and r1f, which psych does not report, is rkf with \code{k = 1}. A model without one of the effects, such as time by item, merges that effect into the error, which changes the estimates of all the components, and so the coefficients.
#'
#' Each argument must be one finite number, so a component name that is not in the table stops the function instead of giving wrong or missing results. ANOVA estimates of variance components can be negative, mostly in small samples. They are used as they are, as in psych, with a warning: a coefficient that uses a negative component can be below 0 or above 1.
#' @references Cranford, J. A., Shrout, P. E., Iida, M., Rafaeli, E., Yip, T., &
#'   Bolger, N. (2006). A procedure for evaluating sensitivity to within-person
#'   change: Can mood measures in diary studies detect change reliably?
#'   \emph{Personality and Social Psychology Bulletin, 32}(7), 917–929.
#'
#'   Shrout, P. E., & Lane, S. P. (2012). Psychometrics. In M. R. Mehl & T. S.
#'   Conner (Eds.), \emph{Handbook of research methods for studying daily life}
#'   (pp. 302–320). Guilford Press.
#' @keywords reliability
#' @export
#' @examples
#' set.seed(1)
#' design <- expand.grid(time = 1:3, item = 1:2, person = 1:10)
#' # stable differences between people
#' person <- stats::rnorm(n = 10)
#' # people change differently over time
#' person_time <- matrix(data = stats::rnorm(n = 30, sd = 0.7), nrow = 10)
#' # people answer the items differently
#' person_item <- matrix(data = stats::rnorm(n = 20, sd = 0.4), nrow = 10)
#' response <- person[design$person] + 0.5 * design$time +
#'   person_time[cbind(design$person, design$time)] +
#'   person_item[cbind(design$person, design$item)] +
#'   stats::rnorm(n = nrow(x = design), sd = 0.5)
#' design <- change_data_type(df = design, type = "factor")
#' design$response <- response
#' # all six effects: every pair of time, person and item crossed
#' model <- mixlm::lm(
#'   formula = response ~
#'     r(time) * r(person) + r(item) * r(person) + r(time) * r(item),
#'   data = design
#' )
#' vc <- extract_components(model = model)$components
#' v <- stats::setNames(object = vc$VC, nm = vc$component)
#' compute_shrout(
#'   sperson = v[["person"]],
#'   spersonitem = v[["person:item"]],
#'   stime = v[["time"]],
#'   spersontime = v[["time:person"]],
#'   serror = v[["Residuals"]],
#'   m = 2,
#'   k = 3
#' )
compute_shrout <- function(sperson, spersonitem, stime, spersontime, serror, m, k) {
  components <- list(sperson = sperson, spersonitem = spersonitem, stime = stime, spersontime = spersontime, serror = serror)
  arguments <- c(components, list(m = m, k = k))
  not_number <- !vapply(arguments, function(x) is.numeric(x) && length(x) == 1 && is.finite(x), logical(1))
  if (any(not_number)) {
    stop("these arguments are not one finite number: ", paste(names(arguments)[not_number], collapse = ", "))
  }
  if (m < 1 || k < 1) {
    stop("m and k must be at least 1")
  }
  negative <- names(components)[vapply(components, function(x) isTRUE(x < 0), logical(1))]
  if (length(negative) > 0) {
    warning("negative variance components: ", paste(negative, collapse = ", "), "; the coefficients that use them can be below 0 or above 1", call. = FALSE)
  }
  between <- sperson + spersonitem / m
  km <- as.numeric(k) * m
  r1f <- between / (between + serror / m)
  r1r <- between / (between + stime + spersontime + serror / m)
  rkf <- between / (between + serror / km)
  rkr <- between / (between + stime / k + spersontime / k + serror / km)
  rc <- spersontime / (spersontime + serror / m)
  result <- data.frame(
    measure = c("r1f", "r1r", "rkf", "rkr", "rc"),
    result = c(r1f, r1r, rkf, rkr, rc),
    description = c(
      "Reliability (between persons) of the m-item average at one fixed time point",
      "Reliability (between persons) of the m-item average at one random time point",
      "Reliability (between persons) of the average over m items and k fixed time points",
      "Reliability (between persons) of the average over m items and k random time points",
      "Reliability (within persons) of change"
    )
  )
  return(result)
}
##########################################################################################
# NOTES
##########################################################################################
# RELIABILITY CRONBACH'S ALPHA
# Accepted values .7 for ability tests .8 for cognitive tests. High alpha can be achieved merely by the number of items Cortina (1993)
# Guttman's lambda 6 (smc squared multiple correlation) is the average inter item correlation
# G6 = Guttman's lambda this can be calculated from the squared multiple correlation (smc)
# If we calculate someone's score by taking the average of all of their items (which is the same as adding up the score and dividing by the number of items)
# column raw_alpha = the overall a if that item is not included in the calculation
# r = correlations between each item and the total score from the questionnaire sometimes called item total correlations,the problem of this statistic is that the item is included in the total
# r.drop = the correlation of that item with the scale total if that item is not included in the scale total. Sometimes this is called the item rest correlation or corrected item total correlation
# in a reliable scale items should correlate with the total so we are looking for items that do not correlate with the overall score r.drop should not be below .3
