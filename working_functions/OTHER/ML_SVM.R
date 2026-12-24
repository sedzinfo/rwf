##########################################################################################
# SUPPORT VECTOR MACHINE
##########################################################################################
#' @title Report a support vector machine
#' @description Reports a support vector machine from \code{e1071::svm}: its summary, terms and, for classification, the confusion matrix of its predictions for the validation data, and writes the confusion matrix to an Excel file when \code{file} is given and the model is a classification.
#' @param model object from e1071::svm
#' @param validation_data data frame to predict, with the columns of the training data
#' @param file output filename, without extension; nothing is written when \code{NULL}
#' @param w width of pdf file
#' @param h height of pdf file
#' @param base_size base font size
#' @return list of the model summary (\code{model_summary}), the confusion matrix of the predictions for \code{validation_data} (\code{confusion_matrix}, \code{NULL} for regression) and the model terms (\code{terms})
#' @importFrom stats formula predict
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords ML
#' @export
#' @examples
#' infert_formula <- as.formula(factor(case) ~ age + parity + education + spontaneous + induced)
#' boston_formula <- as.formula(paste("medv ~", paste(names(MASS::Boston)[1:13], collapse = " + ")))
#' train_test_classification <- rwf::k_fold(df = infert, model_formula = infert_formula)
#' train_test_regression <- rwf::k_fold(df = MASS::Boston, model_formula = boston_formula)
#' svm_tune_classification <- e1071::tune(
#'   METHOD = e1071::svm,
#'   train.x = infert_formula,
#'   data = train_test_classification$f$train$f1,
#'   ranges = list(cost = c(seq(0.01, 1, 0.01), 1:100))
#' )
#' svm_classification <- e1071::svm(
#'   formula = infert_formula,
#'   data = train_test_classification$f$train$f1
#' )
#' report_svm(
#'   model = svm_classification,
#'   validation_data = train_test_classification$f$test$f1,
#'   file = file.path(tempdir(), "Classification")
#' )
report_svm <- function(model, validation_data, file = "support_vector_machine", w = 10, h = 10, base_size = 10) {
  variable_names <- all.vars(stats::formula(model$call))
  observed <- validation_data[, variable_names[1]]
  predicted <- stats::predict(model, newdata = validation_data)
  confusion_matrix <- NULL
  # classification only: numeric predictions come from a regression
  if (is.factor(predicted)) {
    observed <- factor(observed, levels = levels(predicted))
    confusion_matrix <- confusion_matrix_percent(observed = observed, predicted = predicted)
  }
  model_summary <- summary(model)
  model_call <- data.frame(call = str_replace_all(string = toString(deparse(model$call)), pattern = fixed(pattern = " "), replacement = ""))
  terms <- model$terms
  result <- list(model_summary = model_summary, confusion_matrix = confusion_matrix, terms = terms)
  # the workbook holds only the confusion matrix, so regression writes none
  if (!is.null(file) && !is.null(confusion_matrix)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_confusion_matrix(df = confusion_matrix, workbook = wb)
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  return(result)
}
##########################################################################################
# NOTES
##########################################################################################
# The model has to pass through a tuning process
##########################################################################################
# CLASSIFICATION OUTPUT
##########################################################################################
# svm_classification$call
# svm_classification$type
# svm_classification$kernel
# svm_classification$cost
# svm_classification$degree
# svm_classification$gamma
# svm_classification$coef0
# svm_classification$nu
# svm_classification$epsilon
# svm_classification$sparse
# svm_classification$scaled
# svm_classification$x.scale$`scaled:center`
# svm_classification$x.scale$`scaled:scale`
# svm_classification$nclasses
# svm_classification$levels
# svm_classification$tot.nSV
# svm_classification$nSV
# svm_classification$labels
# svm_classification$SV
# svm_classification$index
# svm_classification$rho
# svm_classification$compprob
# svm_classification$probA
# svm_classification$probB
# svm_classification$sigma
# svm_classification$coefs
# svm_classification$na.action
# svm_classification$fitted
# svm_classification$decision.values
# svm_classification$residuals
# svm_classification$terms






