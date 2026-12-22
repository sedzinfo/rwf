##########################################################################################
#PLOTGW
##########################################################################################
#for(iinnn_regression$model.list$variables){
#neuralnet::gwplot(nn_regression,selected.covariate=i)
#}
##########################################################################################
#NN
##########################################################################################
#' @title Report for neuralnet::neuralnet
#' @description Reports a neural network from \code{neuralnet::neuralnet}: its results, weights and variables, and for classification the confusion matrix of its predictions for the validation data, and writes the network plot to a PDF file and the tables to an Excel file.
#' @param model object from neuralnet::neuralnet
#' @param validation_data data frame to predict, with the columns of the training data, scaled as the training data
#' @param file output filename, without extension
#' @param w width of pdf file
#' @param h height of pdf file
#' @param base_size base font size
#' @param fast_output if TRUE, the training data are not written to the Excel file
#' @return list of the response (\code{response}), the covariates (\code{covariate}), the training data (\code{data}), the fitted values (\code{net.result}), the generalized weights (\code{generalized_weights}), the result matrix (\code{result_matrix}), the variables (\code{variables}), the call (\code{model_call}) and, for classification, the confusion matrix for \code{validation_data} (\code{confusion_matrix})
#' @importFrom plyr rbind.fill
#' @importFrom grDevices cairo_pdf dev.off
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords ML
#' @export
#' @examples
#' # split first, then scale the predictors to 0-1 with the minimum and maximum of the
#' # training rows only; the outcome keeps its units
#' scale_to_train <- function(train, test, predictors) {
#'   minimum <- sapply(train[, predictors], min)
#'   range <- sapply(train[, predictors], max) - minimum
#'   train[, predictors] <- scale(train[, predictors], center = minimum, scale = range)
#'   test[, predictors] <- scale(test[, predictors], center = minimum, scale = range)
#'   return(list(train = train, test = test))
#' }
#' infert_predictors <- c("age", "parity", "spontaneous", "induced")
#' infert_formula <- as.formula(paste("case ~", paste(infert_predictors, collapse = " + ")))
#' infert_split <- rwf::k_fold(df = infert[, c("case", infert_predictors)], model_formula = infert_formula)
#' infert_scaled <- scale_to_train(
#'   train = infert_split$f$train$f1,
#'   test = infert_split$f$test$f1,
#'   predictors = infert_predictors
#' )
#' nn_classification <- neuralnet::neuralnet(infert_formula, data = infert_scaled$train, linear.output = FALSE)
#' report_nn(model = nn_classification, validation_data = infert_scaled$test, file = file.path(tempdir(), "Classification"))
#' boston_predictors <- names(MASS::Boston)[1:13]
#' boston_formula <- as.formula(paste("medv ~", paste(boston_predictors, collapse = " + ")))
#' boston_split <- rwf::k_fold(df = MASS::Boston, model_formula = boston_formula)
#' boston_scaled <- scale_to_train(
#'   train = boston_split$f$train$f1,
#'   test = boston_split$f$test$f1,
#'   predictors = boston_predictors
#' )
#' nn_regression <- neuralnet::neuralnet(boston_formula, data = boston_scaled$train, hidden = 3, linear.output = TRUE, threshold = 0.5, stepmax = 1e6)
#' report_nn(model = nn_regression, validation_data = boston_scaled$test, file = file.path(tempdir(), "Regression"))
report_nn <- function(model, validation_data, file = "nn", w = 10, h = 10, base_size = 10, fast_output = TRUE) {
  model_variables <- all.vars(formula(model))
  observed <- validation_data[, model_variables[1]]
  predicted <- predict(model, validation_data)
  # classification only: a linear output is a regression
  if (!model$linear.output) {
    confusion_matrix <- confusion_matrix_percent(observed = observed, predicted = ifelse(predicted[, 1] > .5, 1, 0))
  }
  model_call <- data.frame(Call = trimws(toString(deparse(model$call))), linear.output = model$linear.output)
  response <- data.frame(model$response)
  covariate <- data.frame(model$covariate)
  data <- data.frame(model$data)
  model_response <- data.frame(response.variable = model$model.list$response)
  model_variables <- data.frame(variables = model$model.list$variables)
  variables <- plyr::rbind.fill(model_variables, model_response)
  net.result <- data.frame(Result = model$net.result[[1]])
  generalized_weights <- data.frame(model$generalized.weights)
  result_matrix <- data.frame(model$result.matrix)
  result <- list(
    response = response, covariate = covariate, data = data, net.result = net.result, generalized_weights = generalized_weights, result_matrix = result_matrix,
    variables = variables, model_call = model_call, net.result = net.result
  )
  grDevices::cairo_pdf(invisible(paste0(file, ".pdf")), onefile = TRUE, width = w, height = h)
  plot(model, rep = "best")
  grDevices::dev.off()
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    if (!model$linear.output) {
      excel_confusion_matrix(df = confusion_matrix, workbook = wb)
    }
    if (!fast_output == TRUE) {
      excel_critical_value(df = result$data, workbook = wb, sheet = "Data", numFmt = "#0.00")
    }
    excel_critical_value(df = result$response, workbook = wb, sheet = "Response", numFmt = "#0.00")
    excel_critical_value(df = result$covariate, workbook = wb, sheet = "Covariate", numFmt = "#0.00")
    excel_critical_value(df = result$net.result, workbook = wb, sheet = "NetResult", numFmt = "#0.00")
    excel_critical_value(df = result$result_matrix, workbook = wb, sheet = "Result", numFmt = "#0.00")
    excel_critical_value(df = result$variables, workbook = wb, sheet = "variables", numFmt = "#0.00")
    excel_critical_value(df = result$model_call, workbook = wb, sheet = "Call", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  if (!model$linear.output) {
    result$confusion_matrix <- confusion_matrix
  }
  return(result)
}
##########################################################################################
#NOTES
##########################################################################################
#model$err.fct
#model$act.fct
#model$weights
#model$startweights
##########################################################################################
#REGRESSIONOUTPUT
##########################################################################################
#nn_regression$call
#nn_regression$response
#nn_regression$covariate
#nn_regression$model.list
#nn_regression$model.list$response
#nn_regression$model.list$variables
#nn_regression$err.fct()
#nn_regression$act.fct()
#nn_regression$linear.output
#nn_regression$data
#nn_regression$net.result
#nn_regression$weights
#nn_regression$startweights
#nn_regression$generalized.weights
#nn_regression$result.matrix
