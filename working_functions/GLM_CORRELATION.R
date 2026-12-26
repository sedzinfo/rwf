##########################################################################################
# CORRELATION MATRIX PLOT
##########################################################################################
#' @title Plot a correlation matrix
#' @description Plots a correlation matrix as a heatmap with the coefficients in the cells, showing the upper triangle of a symmetric matrix and every cell of any other, such as the x-by-y tables of \code{\link{report_choric_serial}}.
#' @param mydata correlation matrix, or a table of the correlations between two sets of variables
#' @param title plot title
#' @param base_size base font size
#' @param fill_limits lower limit, midpoint and upper limit of the fill scale
#' @return ggplot object
#' @importFrom ggplot2 ggplot aes geom_tile scale_fill_gradient2 geom_text theme_bw theme element_text element_blank guides guide_colorbar labs
#' @importFrom reshape2 melt
#' @keywords correlation
#' @export
#' @examples
#' plot_corrplot(mydata = stats::cor(mtcars), title = "Correlation")
#' plot_corrplot(mydata = stats::cor(mtcars), base_size = 20)
#' plot_corrplot(
#'   mydata = stats::cor(
#'     mtcars[, c("mpg", "hp", "wt")],
#'     mtcars[, c("cyl", "gear")]
#'   ),
#'   title = "x by y"
#' )
plot_corrplot <- function(mydata, title = "", base_size = 10, fill_limits = c(-1, 0, 1)) {
  var1 <- var2 <- value <- NULL
  cells <- round(as.matrix(mydata), 2)
  # a symmetric matrix holds each correlation twice; a table of x by y variables holds each once
  if (isSymmetric(cells)) {
    cells <- matrix_triangle(m = cells, type = "upper")
  }
  melted_cormat <- reshape2::melt(cells, na.rm = TRUE, varnames = c("var1", "var2"))
  plot <- ggplot2::ggplot(melted_cormat, ggplot2::aes(var2, var1, fill = value)) +
    ggplot2::geom_tile(color = "white") +
    ggplot2::scale_fill_gradient2(midpoint = fill_limits[2], limit = fill_limits[c(1, 3)]) +
    ggplot2::geom_text(ggplot2::aes(var2, var1, label = value), color = "black", size = base_size / 4) +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      axis.text.x = ggplot2::element_text(angle = 45, vjust = 1, hjust = 1),
      axis.title.x = ggplot2::element_blank(),
      axis.title.y = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      panel.background = ggplot2::element_blank(),
      legend.justification = c(1, 0),
      legend.position = "none"
    ) +
    ggplot2::guides(fill = ggplot2::guide_colorbar(barwidth = 7, barheight = 1, title.position = "top", title.hjust = 0.5)) +
    ggplot2::labs(title = title)
  return(plot)
}
##########################################################################################
# POWER
##########################################################################################
#' @title Compute r power curve
#' @description Computes the power of the test of a correlation for every sample size from 10 to \code{n}, and plots the power curve.
#' @param n number of observations
#' @param r correlation coefficient
#' @param sig.level alpha (type I error probability)
#' @param alternative a character string specifying the alternative hypothesis, which must be one of "two.sided" (default), "greater" or "less"
#' @param title plot title
#' @param base_size base font size
#' @return list with \code{plot}, the power curve, and \code{power_table}, the power at each sample size (its column \code{p} holds the alpha, \code{sig.level}, not a p value)
#' @import ggplot2
#' @importFrom pwr pwr.r.test
#' @importFrom plyr rbind.fill
#' @keywords correlation
#' @export
#' @examples
#' compute_power_r(
#'   n = 100,
#'   r = .5,
#'   sig.level = .05,
#'   alternative = c("two.sided")
#' )
compute_power_r <- function(n = 100, r = NULL, sig.level = 0.05, alternative = c("two.sided", "less", "greater"), title = "", base_size = 10) {
  power <- NULL
  df_power <- data.frame()
  for (i in 10:n) {
    result <- pwr::pwr.r.test(n = i, r = r, sig.level = sig.level, power = NULL, alternative = alternative)
    df_result <- data.frame(n = result$n, r = result$r, p = result$sig.level, power = result$power, alternative = result$alternative, method = result$method)
    df_power <- plyr::rbind.fill(df_power, df_result)
  }
  plot <- ggplot(df_power, aes(x = n, y = power)) +
    geom_point(alpha = 1) +
    geom_line() +
    labs(
      x = "Observations", y = "Power",
      title = title,
      caption = paste0("r power curve:", " r = ", round(r, 2), ", alpha = ", sig.level, ", alternative = ", df_power$alternative[1])
    ) +
    lims(y = c(0, 1)) +
    theme_bw(base_size = base_size)
  result <- list(plot = plot, power_table = df_power)
  return(result)
}
##########################################################################################
# POWER
##########################################################################################
#' @title Compute power curves for a correlation matrix
#' @description Computes power curves for the smallest, largest, mean and median absolute correlation of a correlation matrix.
#' @param m correlation matrix
#' @param ... arguments passed to compute_power_r
#' @return list with \code{plot}, the four power curves on one page (a list of recorded plots), and \code{power_table}, the power at each sample size for the four correlations
#' @keywords correlation
#' @export
#' @examples
#' compute_power_r_matrix(
#'   m = stats::cor(mtcars, use = "pairwise.complete.obs"),
#'   n = 100
#' )
compute_power_r_matrix <- function(m, ...) {
  diag(m) <- NA
  minimum <- compute_power_r(r = min(abs(m), na.rm = TRUE), title = "Min absolute r in Correlation Matrix", ...)
  maximum <- compute_power_r(r = max(abs(m), na.rm = TRUE), title = "Max absolute r in Correlation Matrix", ...)
  mean <- compute_power_r(r = mean(abs(m), na.rm = TRUE), title = "Mean absolute r in Correlation Matrix", ...)
  median <- compute_power_r(r = stats::median(abs(m), na.rm = TRUE), title = "Median absolute r in Correlation Matrix", ...)
  df_power <- rbind(minimum$power_table, maximum$power_table, mean$power_table, median$power_table)
  plot <- plot_multiplot(minimum$plot, maximum$plot, mean$plot, median$plot)
  result <- list(plot = plot, power_table = df_power)
  return(result)
}
##########################################################################################
# BIVARIATE CORRELATION
##########################################################################################
# Assumptions: For Pearson one variable can be categorical provided there are only two categories
# result<-stats::cor(generate_correlation_matrix())
# result<-rcorr(generate_correlation_matrix())
# result<-cor.test(generate_correlation_matrix())
# result<-rcorr.adjust(cordata,type="pearson",use="complete") # Corrected values for multiple bivariate correlations
##########################################################################################
# CORRELATION MATRIX
##########################################################################################
#' @title Report correlation matrix
#' @description Computes correlations with p values, adjusted p values and confidence intervals, plots them, and writes them to PDF and Excel files when \code{file} is given.
#' @param x matrix or dataframe
#' @param y a second matrix or dataframe with the same number of rows as x
#' @param file output filename
#' @param w width of pdf file
#' @param h height of pdf file
#' @param base_size base font size
#' @param use "pairwise" is the default value and will do pairwise deletion of cases. "complete" will select just complete cases
#' @param method "pearson", "spearman" or "kendall"
#' @param adjust "holm", "hochberg", "hommel", "bonferroni", "BH", "BY", "fdr", "none"
#' @param alpha alpha level of confidence intervals
#' @param ci By default, confidence intervals are found. However, this slows the computation down a lot. So, for just the rs, ts and ps, set ci=FALSE.
#' @param scatterplot if TRUE it will output scatterplots
#' @return list of data frames: \code{r_lower}, \code{r_squared_lower}, \code{p_lower}, \code{p_lower_adjusted}, \code{t_lower}, \code{n_lower} and \code{se_lower} (the lower triangles of the matrices), \code{ci} (the confidence intervals) and \code{call} (the arguments used)
#' @importFrom psych corr.test
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords correlation
#' @export
#' @examples
#' report_correlation(x = generate_missing(mtcars[, 1:3], 10))
#' report_correlation(
#'   x = generate_missing(mtcars[, 1:3], 10),
#'   file = file.path(tempdir(), "correlation"), scatterplot = TRUE
#' )
#' report_correlation(
#'   x = mtcars[, 1:3],
#'   file = file.path(tempdir(), "correlation")
#' )
report_correlation <- function(x, y = NULL, use = "pairwise", method = "pearson", adjust = "holm", alpha = .05, ci = TRUE, file = NULL, w = 10, h = 10, base_size = 20, scatterplot = TRUE) {
  function_arguments <- c("Use", "Method", "Adjustment for Probability values", "Alpha", "Confidence Interval")
  function_values <- c(use, method, adjust, alpha, ci)
  x <- data.frame(change_data_type(x, type = "numeric"))
  result <- psych::corr.test(x, y, use, method, adjust, alpha, ci)
  n_lower <- matrix_triangle(result$n, off_diagonal = NA, diagonal = NA, type = "lower")
  if (length(n_lower) == 1) {
    n_lower[1, 1] <- result$n
    n_lower <- data.frame(n_lower)
    names(n_lower) <- "n"
  }
  correlation_result <- list(
    r_lower = data.frame(matrix_triangle(result$r, off_diagonal = NA, diagonal = NA, type = "lower")),
    r_squared_lower = data.frame(matrix_triangle(result$r * result$r, off_diagonal = NA, diagonal = NA, type = "lower")),
    p_lower = data.frame(matrix_triangle(result$p, off_diagonal = NA, diagonal = NA, type = "lower")),
    p_lower_adjusted = data.frame(matrix_triangle(symmetric_matrix(matrix_triangle(result$p, off_diagonal = NA, diagonal = NA, type = "upper"), duplicate = "upper", diagonal = NA), type = "lower")),
    t_lower = data.frame(matrix_triangle(result$t, off_diagonal = NA, diagonal = NA, type = "lower")),
    n_lower = n_lower,
    se_lower = data.frame(matrix_triangle(result$se, off_diagonal = NA, diagonal = NA, type = "lower")),
    ci = data.frame(result$ci, result$ci.adj),
    call = data.frame(function_arguments, function_values)
  )

  corrplot <- plot_corrplot(result$r, base_size = base_size)
  report_pdf(corrplot, file = file, title = "corrplot", w = w, h = h)
  if (scatterplot) {
    scatterplot <- plot_scatterplot(x, base_size = base_size, coord_equal = FALSE, all_orders = FALSE, title = "", combinations = NULL)
    report_pdf(plotlist = scatterplot, file = file, title = "scatterplot", w = w, h = h)
    results <- list(scatterplot, correlation_result)
  }
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_matrix(correlation_result$r_lower, wb, sheet = "r", conditional_formatting = TRUE, numFmt = "#0.00", comment = NULL)
    excel_matrix(correlation_result$r_squared_lower, wb, sheet = "r_squared", conditional_formatting = TRUE, numFmt = "#0.00", comment = NULL)
    excel_matrix(correlation_result$p_lower, wb, sheet = "p", conditional_formatting = TRUE, numFmt = "#0.00", comment = NULL)
    excel_matrix(correlation_result$p_lower_adjusted, wb, sheet = "p_adjusted", conditional_formatting = TRUE, numFmt = "#0.00", comment = NULL)
    excel_matrix(correlation_result$t_lower, wb, sheet = "t", conditional_formatting = TRUE, numFmt = "#0.00")
    excel_matrix(correlation_result$n_lower, wb, sheet = "N", conditional_formatting = TRUE, numFmt = "#0")
    excel_matrix(correlation_result$se_lower, wb, sheet = "SE", conditional_formatting = TRUE, numFmt = "#0.00")
    excel_matrix(correlation_result$ci, wb, sheet = "CI", numFmt = "#0.00")
    excel_matrix(correlation_result$call, wb, sheet = "Call")
    openxlsx::saveWorkbook(wb, file = filename, overwrite = TRUE)
  }
  return(correlation_result)
}
##########################################################################################
# TETRACHORIC POLYCHORIC CORRELATION
##########################################################################################
# Same as above with one variable being dichotomous
# Point Biserial when there is a Discrete dichotomy
# Biserial when there is a Continuous dichotomy
##########################################################################################
# TETRACHORIC POLYCHORIC BISERIAL POLYSERIAL
##########################################################################################
#' @title Report polychoric tetrachoric polyserial biserial correlation
#' @description Computes tetrachoric, polychoric, polyserial or biserial correlations, plots them, and writes them to PDF and Excel files when \code{file} is given.
#' @param x the input, in one of four forms:\cr
#' a) a data frame or matrix of dichotomous data (e.g., the lsat6 from the bock data set) or discrete numerical (i.e., not too many levels, e.g., the big 5 data set, bfi) for polychoric, or continuous for the case of biserial and polyserial\cr
#' b) a 2 x 2 table of cell counts or cell frequencies (for tetrachoric) or an n x m table of cell counts (for both tetrachoric and polychoric)\cr
#' c) a vector with elements corresponding to the four cell frequencies (for tetrachoric)\cr
#' d) a vector with elements of the two marginal frequencies (row and column) and the comorbidity (for tetrachoric)\cr
#' @param y matrix or dataframe of discrete scores, used only by polyserial (ordered categories, not too many) and biserial (dichotomous)
#' @param file output filename
#' @param w width of pdf file
#' @param h height of pdf file
#' @param type "tetrachoric" "polychoric" "polyserial" "biserial"
#' @param ... arguments passed to the psych function that \code{type} selects: \code{psych::tetrachoric()}, \code{psych::polychoric()}, \code{psych::polyserial()} or \code{psych::biserial()}
#' @return for tetrachoric and polychoric, the result of \code{psych::tetrachoric} or \code{psych::polychoric} (a list with \code{rho}, \code{tau} and others); for polyserial and biserial, a data frame of correlations
#' @importFrom psych tetrachoric polychoric polyserial biserial
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords correlation
#' @export
#' @examples
#' report_choric_serial(
#'   x = generate_data(min = 0, max = 1, type = "uniform"),
#'   type = "tetrachoric", file = file.path(tempdir(), "tetrachoric")
#' )
#' report_choric_serial(
#'   x = generate_data(nrows = 100, min = 1, max = 5, type = "uniform"),
#'   type = "polychoric"
#' )
#' report_choric_serial(
#'   x = mtcars[, c("mpg", "hp", "wt")], y = mtcars[, c("cyl", "gear", "carb")],
#'   type = "polyserial", file = file.path(tempdir(), "polyserial")
#' )
#' report_choric_serial(
#'   x = mtcars[, c("mpg", "hp", "wt")], y = mtcars[, c("am", "vs")],
#'   type = "biserial", file = file.path(tempdir(), "biserial")
#' )
report_choric_serial <- function(x, y = NULL, file = NULL, w = 10, h = 10, type = "tetrachoric", ...) {
  if (type == "tetrachoric") {
    result <- psych::tetrachoric(x, ...)
  }
  if (type == "polychoric") {
    result <- psych::polychoric(x, ...)
  }
  if (type == "polyserial") {
    result <- data.frame(psych::polyserial(x, y, ...))
  }
  if (type == "biserial") {
    result <- data.frame(psych::biserial(x, y, ...))
  }

  if (type == "polyserial" || type == "biserial") {
    report_pdf(plot_corrplot(mydata = result, title = type), w = w, h = h, file = file, title = type)
    report_dataframe(df = result, sheet = type, file = file)
  }

  if (type == "tetrachoric" || type == "polychoric") {
    report_pdf(plot_corrplot(mydata = result$rho, title = type), w = w, h = h, file = file, title = type)
    if (!is.null(file)) {
      filename <- paste0(file, ".xlsx")
      if (file.exists(filename)) file.remove(filename)
      wb <- openxlsx::createWorkbook()
      excel_matrix(df = data.frame(result$rho), workbook = wb, sheet = "R", conditional_formatting = TRUE, comment = NULL)
      excel_matrix(df = data.frame(result$rho * result$rho), workbook = wb, sheet = "R Squared", conditional_formatting = TRUE, comment = NULL)
      excel_matrix(df = data.frame(result$tau), workbook = wb, sheet = "Tau", comment = NULL)
      excel_matrix(df = data.frame(Observations = result$n.obs), workbook = wb, sheet = "Observations", comment = NULL)
      excel_matrix(df = data.frame(call = toString(result$Call)), workbook = wb, sheet = "Call", comment = NULL)
      openxlsx::saveWorkbook(wb, file = filename, overwrite = TRUE)
    }
  }
  return(result)
}
##########################################################################################
# PARTIAL CORRELATION
##########################################################################################
# The first two variables are for the correlation,the rest are the control variables
# partial.results<-pstats::cor(c("V1","V2","V3","V4"),var(cordata))
# partial.results
# pcor.test(partial.results,2,numberofcases)
##########################################################################################
# SEMI PARTIAL CORRELATION
##########################################################################################
