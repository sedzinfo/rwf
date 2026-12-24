##########################################################################################
# LDA
##########################################################################################
#' @title Report a linear discriminant analysis
#' @description Reports a linear discriminant analysis from \code{MASS::lda}: priors, group means, coefficients and the confusion matrix of its predictions on the training data (resubstitution, so its accuracy is optimistic), and writes them to an Excel file when \code{file} is given.
#' @param model object from MASS::lda
#' @param file output filename, without extension
#' @return list with \code{prior_counts}, \code{means}, \code{coefficients}, \code{terms}, \code{model_description} (the number of observations and, in \code{SDV}, the singular value of each linear discriminant), \code{cmatrix} (from \code{confusion_matrix_percent}) and \code{call}
#' @details \code{SDV} holds the singular values \eqn{d_j}{d_j} of \code{MASS::lda}, not standard deviations: \eqn{d_j}{d_j} is the ratio of the between-group to the within-group standard deviation on linear discriminant j. The proportion of trace that \code{print(model)} shows is \deqn{\frac{d_j^2}{\sum_k d_k^2}}{d_j^2 / sum_k d_k^2}
#' @importFrom stats get_all_vars predict model.frame
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords ML
#' @export
#' @examples
#' model <- MASS::lda(formula = case ~ ., data = infert)
#' result <- report_lda(model = model)
#' result <- report_lda(model = model, file = file.path(tempdir(), "lda"))
#' model <- MASS::lda(formula = Species ~ ., data = iris)
#' result <- report_lda(model = model, file = file.path(tempdir(), "lda"))
report_lda <- function(model, file = NULL) {
  prior_counts <- data.frame(prior = model$prior, counts = model$counts, mean = model$means)
  terms <- model$terms
  scaling <- model$scaling
  model_description <- data.frame(Observations = model$N, SDV = model$svd)
  comment_description <- list(
    Observations = "Number of observations used to fit the model",
    SDV = "Singular value of each linear discriminant, not a standard deviation: the ratio of the between-group to the within-group standard deviation on it. SDV^2 / sum(SDV^2) is its proportion of trace"
  )
  call <- data.frame(call = str_replace_all(string = toString(deparse(model$call)), pattern = fixed(pattern = " "), replacement = ""))
  predicted <- stats::predict(model)
  observed <- stats::get_all_vars(model$call, stats::model.frame(model))[, 1]
  cmatrix <- confusion_matrix_percent(observed = observed, predicted = predicted$class)
  result <- list(prior_counts = prior_counts, means = model$means, coefficients = scaling, terms = terms, model_description = model_description, cmatrix = cmatrix, call = call)
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(df = result$coefficients, workbook = wb, sheet = "Coefficients", numFmt = "#0.00")
    excel_confusion_matrix(df = cmatrix, workbook = wb, title = "Predictions on the training data (resubstitution), so the accuracy is optimistic. Rows: predicted class. Columns: observed class. p column: precision; p row: recall; bottom right: accuracy")
    excel_critical_value(df = result$prior_counts, workbook = wb, sheet = "Priors and Counts", numFmt = "#0.00")
    excel_critical_value(df = result$means, workbook = wb, sheet = "Means", numFmt = "#0.00")
    excel_critical_value(df = result$model_description, workbook = wb, sheet = "Descriptives", comment = comment_description, numFmt = "#0.00")
    excel_critical_value(df = result$call, workbook = wb, sheet = "Call", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb, invisible(paste0(filename)), TRUE)
  }
  return(result)
}
##########################################################################################
# NOTES
##########################################################################################
# plot(model)
##########################################################################################
# NOTES
##########################################################################################
# model$prior
# model$counts
# model$means
# model$scaling
# model$lev
# model$svd
# model$N
# model$call
# model$terms
# model$xlevels
