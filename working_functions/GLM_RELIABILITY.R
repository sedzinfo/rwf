##########################################################################################
# PLOT MTMM
##########################################################################################
#' @title Multitrait-multimethod (MTMM) matrix plot
#' @description Visualizes a Campbell-Fiske multitrait-multimethod matrix as a
#'   faceted tile plot. For each trait-method combination the function computes
#'   a scale score (row mean of items), calculates Cronbach's alpha (shown on
#'   the diagonal), and correlates all scale scores across traits and methods.
#'   Each cell is color-coded by its MTMM classification, making it easy to
#'   evaluate convergent and discriminant validity at a glance.
#' @param df A data frame in long format where each row corresponds to one
#'   subject under one method. Item response columns must be present for all
#'   traits and methods.
#' @param key A named list mapping trait names to character vectors of item
#'   column names, e.g. \code{list(t1 = c("x1","x2","x3"), t2 = c("x4","x5","x6"))}.
#' @param method Character string giving the name of the column that identifies
#'   the measurement method for each row.
#' @param subject Character string giving the name of the column that identifies
#'   the subject (used to align scores across methods).
#' @param title Character string appended to the plot title. Default is \code{""}.
#' @return A \code{ggplot} object showing a faceted tile plot where rows and
#'   columns correspond to traits, facets correspond to method pairs, cell
#'   values are correlations (or alpha on the diagonal), and fill color
#'   encodes one of four MTMM relationship types:
#'   \describe{
#'     \item{monotrait-monomethod (reliability)}{Same trait, same method — Cronbach's alpha.}
#'     \item{monotrait-heteromethod (validity)}{Same trait, different methods — convergent validity.}
#'     \item{heterotrait-monomethod}{Different traits, same method — discriminant validity within method.}
#'     \item{heterotrait-heteromethod}{Different traits, different methods — discriminant validity across methods.}
#'   }
#' @importFrom stats cor
#' @importFrom reshape2 melt
#' @importFrom stringr str_split_fixed str_replace
#' @keywords reliability
#' @export
#' @examples
#' set.seed(12345)
#' population_model <- "t1=~x1+.9*x2+.9*x3
#'                      t2=~x4+.9*x5+.9*x6
#'                      t3=~x7+.9*x8+.9*x9"
#' model_data <- lavaan::simulateData(population_model, sample.nobs = 1000)
#' model_data <- model_data[sample(1:1000, 1000, TRUE), ]
#' model_data <- rbind(model_data, model_data, model_data)
#' model_data$method <- c(rep("m1", 1000), rep("m2", 1000), rep("m3", 1000))
#' model_data$id <- rep(1:1000, 3)
#' key <- list(t1 = paste0("x", 1:3), t2 = paste0("x", 4:6), t3 = paste0("x", 7:9))
#' plot_mtmm(df = model_data, key = key, method = "method", subject = "id")
plot_mtmm <- function(df, key, method, subject, title = "") {
  trait_x <- trait_y <- type <- value <- NULL
  trait <- data.frame(subject = df[, subject])
  alpha_result <- list()
  for (z in unique(df[, method])) {
    for (i in names(key)) {
      trait[, paste0(i, ".", z)] <- rowMeans(df[df[, method] %in% z, key[[i]]], na.rm = TRUE)
      alpha_result[[paste0(i, ".", z)]] <- compute_raw_alpha(df[df[, method] %in% z, key[[i]]])
    }
  }
  alphas <- data.frame(scale = names(unlist(alpha_result)), rel = unlist(alpha_result))
  cors <- stats::cor(trait[2:length(trait)], use = "pairwise")
  corm <- reshape2::melt(cors)
  corm <- corm[corm[, "Var1"] != corm[, "Var2"], ]
  rel <- alphas
  names(rel) <- c("Var1", "value")
  rel$Var2 <- rel$Var1
  rel <- rel[which(rel$Var1 %in% colnames(cors)), c("Var1", "Var2", "value")]
  corm <- rbind(corm, rel)
  corm[, c("trait_X", "method_X")] <- stringr::str_split_fixed(corm$Var1, "\\.", n = 2)
  corm[, c("trait_Y", "method_Y")] <- stringr::str_split_fixed(corm$Var2, "\\.", n = 2)
  corm[, c("var1.s", "var2.s")] <- t(apply(corm[, c("Var1", "Var2")], 1, sort))
  corm[which(corm[, "trait_X"] == corm[, "trait_Y"] & corm[, "method_X"] != corm[, "method_Y"]), "type"] <- "monotrait-heteromethod (validity)"
  corm[which(corm[, "trait_X"] != corm[, "trait_Y"] & corm[, "method_X"] == corm[, "method_Y"]), "type"] <- "heterotrait-monomethod"
  corm[which(corm[, "trait_X"] != corm[, "trait_Y"] & corm[, "method_X"] != corm[, "method_Y"]), "type"] <- "heterotrait-heteromethod"
  corm[which(corm[, "trait_X"] == corm[, "trait_Y"] & corm[, "method_X"] == corm[, "method_Y"]), "type"] <- "monotrait-monomethod (reliability)"
  corm$trait_X <- factor(corm$trait_X)
  corm$method_X <- factor(corm$method_X)
  corm$trait_Y <- factor(corm$trait_Y, levels = rev(levels(corm$trait_X)))
  corm$method_Y <- factor(corm$method_Y, levels = levels(corm$method_X))
  corm <- corm[order(corm$method_X, corm$trait_X), ]
  corm <- corm[!duplicated(corm[, c("var1.s", "var2.s")]), ]
  names(corm) <- tolower(names(corm))
  ggplot(data = corm) +
    geom_tile(aes(x = trait_x, y = trait_y, fill = type), size = 5) +
    geom_text(aes(x = trait_x, y = trait_y, label = stringr::str_replace(round(value, 2), "0\\.", "."))) +
    facet_grid(method_y ~ method_x) +
    labs(x = "", y = "", title = paste("Multitrait Multimethod Matrix", title)) +
    theme_bw(base_size = 10) +
    theme(
      panel.background = element_rect(colour = NA),
      panel.grid.minor = element_blank(),
      axis.line = element_line(),
      strip.background = element_blank(),
      panel.grid = element_blank(),
      axis.text.x = element_text(angle = 45, hjust = 1),
      legend.title = element_blank()
    ) +
    scale_fill_brewer("type")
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
#' key <- list(f1 = paste0("x", 1:3), f2 = paste0("x", 4:6), f3 = paste0("x", 7:9))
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
#' df <- round(generate_correlation_matrix(correlation_matrix, nrows = 1000), 0) + 5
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
#' df <- round(generate_correlation_matrix(correlation_matrix = correlation_matrix, nrows = 1000), 0) + 5
#' psych::alpha(df)
#' compute_alpha_diagnostics(df = df)
compute_alpha_diagnostics <- function(df) {
  covariance_matrix <- stats::cov(df, use = "pairwise.complete.obs")
  total <- rowMeans(df, na.rm = TRUE)
  alpha_if_removed <- item_total <- item_total_drop <- c()
  for (i in seq_len(length(df))) {
    alpha_if_removed[i] <- compute_raw_alpha(df = df[, -i])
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
#' df <- round(generate_correlation_matrix(correlation_matrix, nrows = 1000), 0) + 5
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
#' @title Cronbach's alpha reliability report for multiple scales
#' @description Computes Cronbach's alpha and a comprehensive set of
#'   item-level reliability statistics for one or more scales using
#'   \code{psych::alpha()}. Supports item reversal, bootstrap confidence
#'   intervals, and optional Excel export. Scales are classified by their
#'   alpha value (Unacceptable < 0.60, Acceptable 0.60–0.70, Good and
#'   Acceptable 0.70–0.80, Good 0.80–0.90, Excellent > 0.90).
#' @param df A data frame containing all item columns.
#' @param key A named list where each name is a scale label and each element
#'   is a character vector of item column names belonging to that scale,
#'   e.g. \code{list(f1 = c("X1","X2","X3"))}. When \code{NULL} (default)
#'   all columns in \code{df} are treated as a single scale named
#'   \code{"dimension"}.
#' @param questions A named list (same structure as \code{key}) of question
#'   label strings to append to item names in the output tables. When
#'   \code{NULL} (default) only column names are used.
#' @param reverse A named list (same structure as \code{key}) of numeric sign
#'   vectors (\code{1} = keep, \code{-1} = reverse) passed to
#'   \code{psych::reverse.code()}. When \code{NULL} (default) no reversal is
#'   applied.
#' @param mini Numeric scalar specifying the minimum possible scale rating
#'   used for item reversal. When \code{NULL} (default) the empirical minimum
#'   is used.
#' @param maxi Numeric scalar specifying the maximum possible scale rating
#'   used for item reversal. When \code{NULL} (default) the empirical maximum
#'   is used.
#' @param file Character string naming the output Excel file (without
#'   extension). When \code{NULL} (default) no file is written. The workbook
#'   contains four sheets: total statistics, bootstrap CIs (if requested),
#'   item statistics, and alpha-if-item-removed.
#' @param ... Additional arguments passed to \code{psych::alpha()}, such as
#'   \code{cumulative}, \code{n.iter} (bootstrap iterations), or
#'   \code{check.keys}.
#' @return A named list with the following elements:
#'   \describe{
#'     \item{result_total}{Scale-level statistics including raw alpha, standardized
#'       alpha, Guttman's Lambda 6, average inter-item correlation, signal-to-noise
#'       ratio, mean, SD, Kaiser criterion, and alpha classification.}
#'     \item{result_boot}{Bootstrap confidence intervals for alpha (only populated
#'       when \code{n.iter > 1} is passed via \code{...}).}
#'     \item{result_item_statistics}{Item-level statistics including corrected and
#'       uncorrected item-total correlations, item mean and SD, and response
#'       frequencies.}
#'     \item{result_dropped}{Alpha-if-item-removed statistics for each item within
#'       each scale.}
#'   }
#' @keywords reliability
#' @export
#' @examples
#' # psych::alpha bootstraps (n.iter) with parallel::mclapply, which set.seed() alone
#' # cannot make reproducible; on a single core the results depend only on the seed
#' op <- options(mc.cores = 1)
#' set.seed(12345)
#' df <- data.frame(matrix(.5, ncol = 6, nrow = 6))
#' correlation_matrix <- as.matrix(df)
#' diag(correlation_matrix) <- 1
#' df <- round(generate_correlation_matrix(correlation_matrix, nrows = 1000), 0) + 5
#' key <- list(
#'   f1 = c("X1", "X2", "X3"),
#'   f2 = c("X4", "X5", "X6")
#' )
#' reverse <- list(
#'   f1 = c(1, 1, 1),
#'   f2 = c(1, 1, 1)
#' )
#' report_alpha(df = df, key = key, cumulative = TRUE, n.iter = 1)
#' report_alpha(df = df, key = key, reverse = reverse, check.keys = FALSE, n.iter = 2)
#' report_alpha(
#'   df = df, key = key, check.keys = FALSE, n.iter = 2,
#'   file = file.path(tempdir(), "alpha")
#' )
#' options(op)
report_alpha <- function(df, key = NULL, questions = NULL, reverse = NULL, mini = NULL, maxi = NULL, file = NULL, ...) {
  comment <- list(
    raw_alpha = toString(c(
      "Cronbach's alpha",
      "\n\nalpha based on covariances",
      "\n\nLambda 3=(n)/(n-1)(1-tr(Vx)/(Vx) = (n)/(n-1)(Vx-tr(Vx)/Vx=alpha",
      "\n\n0.91-1.00 Excellent (however check for multicollinearity problems)",
      "\n\n0.81-0.90 Good",
      "\n\n0.71-0.80 Good and Acceptable",
      "\n\n0.61-0.70 Acceptable",
      "\n\n0.56-0.60 Marginally Acceptable",
      "\n\n0.01-0.55 Unacceptable"
    )),
    std_alpha = "standardized alpha based on correlations",
    "g6(smc)" = toString(c(
      "Guttman's Lambda 6 reliability",
      "\nsquared multiple correlation",
      "\n\nconsiders the amount of variance in each item that can be accounted for the linear regression of all of the other items",
      "\n\nlambda 6=1-sum(e^2)/Vx = 1-sum(1-r^2(smc))/Vx",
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
    mean = toString(c(
      "for total statistics:",
      "\nmean of the scale formed by averaging or summing the items (depending upon the cumulative option)",
      "\n\nfor item statistics:",
      "\nmean of each item"
    )),
    sd = toString(c(
      "for total statistics:",
      "\nstandard deviation of the total score",
      "\n\nfor item statistics:",
      "\nstandard deviation of each item"
    )),
    alpha_drop = "A data frame with all of the above for the case of each item being removed one by one.",
    n = "number of complete cases for the item",
    raw_r = "correlation of each item with the total score, not corrected for item overlap",
    std_r = "correlation of each item with the total score (not corrected for item overlap) if the items were all standardized",
    r_cor = "item whole correlation corrected for item overlap and scale reliability",
    r_drop = "item whole correlation for this item against the scale without this item",
    response_freq = "the frequency of each item response (if less than 20)",
    scores = toString(c(
      "scores are by default the average response for all items that a participant took",
      "\nIf cumulative=TRUE, then these are sum scores."
    )),
    "boot_ci_2_5%" = "bootstrap confidence interval lower bound 2.5%",
    "boot_ci_50%" = "bootstrap confidence interval 50%",
    "boot_ci_97_5%" = "bootstrap confidence interval lower bound 97.5%",
    miss = "proportion of non answered items",
    "alpha se" = "alpha standard error",
    med_r = "median interitem correlation",
    unidim = "index of unidimensionality",
    kaiser_criterion = "number of eigenvalues > 1"
  )
  if (is.null(key)) {
    key <- list(dimension = names(df))
  }
  call_arguments <- match.call()
  call_string <- data.frame(call = gsub(" ", "", gsub("\"", " ", gsub(", ,", ",", toString(unlist(deparse(call_arguments)))))))
  pb <- txtProgressBar(min = 0, max = length(key), style = 3)
  result_total <- result_boot <- result_item_statistics <- result_dropped <- data.frame()
  counter <- 1
  for (sc in names(key)) {
    counter <- counter + 1
    setTxtProgressBar(pb, counter)
    if (length(key[[sc]]) < 2) next
    temp <- df[, key[[sc]]]
    if (!is.null(reverse)) {
      temp <- data.frame(psych::reverse.code(keys = reverse[[sc]], items = df[, key[[sc]]], mini = rep(mini, length(reverse[[sc]])), maxi = rep(maxi, length(reverse[[sc]]))))
    }
    result <- psych::alpha(temp, ...)
    eigenvalues <- NA
    try({
      eigenvalues <- eigen(cor(temp, use = "pairwise.complete.obs"))$values
    })
    kaiser_criterion <- length(eigenvalues[eigenvalues > 1])
    if (!is.null(result$boot.ci)) {
      boot_CI <- data.frame(t(result$boot.ci), check.names = FALSE)
      result_total_df <- data.frame(
        dimension = sc,
        items = result$nvar,
        kaiser_criterion = kaiser_criterion,
        result$total,
        boot_CI = boot_CI,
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
        raw_alpha = as.numeric(result$total[1]),
        result$item.stats,
        result$response.freq,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
    )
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
  result_total$alpha_criterion <- NA
  result_total[result_total$raw_alpha < .6, "alpha_criterion"] <- "Unacceptable"
  result_total[result_total$raw_alpha < .7 & result_total$raw_alpha > .6, "alpha_criterion"] <- "Acceptable"
  result_total[result_total$raw_alpha < .8 & result_total$raw_alpha > .7, "alpha_criterion"] <- "Good and Acceptable"
  result_total[result_total$raw_alpha < .9 & result_total$raw_alpha > .8, "alpha_criterion"] <- "Good"
  result_total[result_total$raw_alpha > .9, "alpha_criterion"] <- "Excellent"

  raw_alpha_critical_value <- ">0.60"
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(result_total, wb, "total statistics", critical = list(raw_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment)
    if (!is.null(result$boot.ci)) {
      excel_critical_value(result_boot, wb, "bootstrap", critical = list(raw_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment)
    }
    excel_critical_value(result_item_statistics, wb, "item statistics", critical = list(raw_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment)
    excel_critical_value(result_dropped, wb, "if dropped", critical = list(scale_alpha = raw_alpha_critical_value, raw_alpha = raw_alpha_critical_value), numFmt = "#0.00", comment = comment)
    excel_critical_value(call_string, wb, "call", numFmt = "#0.00")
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
#' design$response <- rowSums(change_data_type(design[, 1:2], type = "numeric")) +
#'   rnorm(90, 0, 0.1)
#' model <- mixlm::lm(response ~ r(time) * r(person) + r(item) * r(person), data = design)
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
#' @title Multilevel reliability coefficients (Shrout and Lane)
#' @description Computes five reliability (generalizability) coefficients for
#'   designs in which each person answers the same items at several time
#'   points, following Cranford et al. (2006) and Shrout and Lane (2012). They
#'   use variance components extracted from a person × item × time mixed model
#'   (see \code{\link{extract_components}}). The coefficients cover
#'   between-person reliability for fixed and random time points and
#'   within-person reliability of change, and suit longitudinal, diary or
#'   repeated-measures studies. \code{rkf}, \code{r1r}, \code{rkr} and
#'   \code{rc} equal \code{RkF}, \code{R1R}, \code{RkR} and \code{Rc} of
#'   \code{psych::multilevel.reliability}; \code{r1f} is \code{rkf} with
#'   \code{k = 1}.
#' @param sperson Variance component of the person main effect.
#' @param spersonitem Variance component of the person × item interaction.
#' @param stime Variance component of the time main effect.
#' @param spersontime Variance component of the person × time interaction.
#' @param serror Variance component of residual error.
#' @param m Number of items (reports) averaged over.
#' @param k Number of time points averaged over.
#' @return A data frame with one row per reliability coefficient containing
#'   columns \code{measure}, \code{result}, and \code{description}:
#'   \describe{
#'     \item{r1f}{Between-person reliability of the \code{m}-item average at one fixed time point (\code{rkf} with \code{k = 1}).}
#'     \item{r1r}{Between-person reliability of the \code{m}-item average at one random time point (different people measured on different days).}
#'     \item{rkf}{Between-person reliability of scores averaged over \code{m} items and \code{k} fixed time points.}
#'     \item{rkr}{Between-person reliability of scores averaged over \code{m} items and \code{k} random time points.}
#'     \item{rc}{Within-person reliability of change across time points.}
#'   }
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
#' person <- rnorm(10) # stable differences between people
#' person_time <- rnorm(30, 0, 0.7) # people change differently over time
#' response <- person[design$person] +
#'   person_time[(design$person - 1) * 3 + design$time] +
#'   rnorm(nrow(design), 0, 0.5)
#' design <- change_data_type(design, type = "factor")
#' design$response <- response
#' model <- mixlm::lm(response ~ r(time) * r(person) + r(item) * r(person), data = design)
#' vc <- extract_components(model)$components
#' v <- stats::setNames(vc$VC, vc$component)
#' compute_shrout(
#'   sperson = v[["person"]], spersonitem = v[["person:item"]], stime = v[["time"]],
#'   spersontime = v[["time:person"]], serror = v[["Residuals"]], m = 2, k = 3
#' )
compute_shrout <- function(sperson, spersonitem, stime, spersontime, serror, m, k) {
  instruction <- data.frame(
    measure = c("r1f", "r1r", "rkf", "rkr", "rc"),
    description = c(
      "Reliability (between persons) of the m-item average at one fixed time point",
      "Reliability (between persons) of the m-item average at one random time point",
      "Reliability (between persons) of average measures taken over fixed m items and fixed k times",
      "Reliability (between persons) of the average over m items and k random time points",
      "Reliability (within persons) of change"
    )
  )
  km <- m * k
  r1f <- (sperson + spersonitem / m) / (sperson + spersonitem / m + serror / m)
  r1r <- (sperson + spersonitem / m) / (sperson + spersonitem / m + stime + spersontime + serror / m) # Different people different days
  rkf <- (sperson + spersonitem / m) / (sperson + spersonitem / m + serror / km)
  rkr <- (sperson + spersonitem / m) / (sperson + spersonitem / m + stime / k + spersontime / k + serror / km)
  rc <- (spersontime) / (spersontime + (serror / m))
  result <- data.frame(
    measure = c("r1f", "rkf", "rkr", "r1r", "rc"),
    result = c(r1f, rkf, rkr, r1r, rc = rc)
  )
  result <- merge(result, instruction, all = TRUE)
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
