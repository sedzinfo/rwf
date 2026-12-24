##########################################################################################
# RANDOM FOREST
##########################################################################################
#' @title Report a random forest
#' @description Reports a random forest from \code{randomForest::randomForest}: its settings, errors and variable importance, and for classification forests the confusion matrices, margins and outliers, and writes plots to a PDF file and tables to an Excel file when \code{file} is given.
#' @param model object from randomForest::randomForest
#' @param validation_data data frame to predict, with the columns of the training data
#' @param file output filename, without extension; nothing is written when \code{NULL}
#' @param w width of pdf file
#' @param h height of pdf file
#' @param base_size base font size
#' @param fast if TRUE error values are not saved in output
#' @return list of the model settings (\code{model_description}), the confusion matrix of the predictions for \code{validation_data} (\code{confusion_matrix}, \code{NULL} for regression), the train and test confusion matrices of the forest (\code{confusion_matrix_model}, empty for regression), the variable importance (\code{importance}), the outlying measures (\code{outliers}, empty for regression) and the errors by number of trees (\code{error})
#' @importFrom randomForest margin outlier
#' @importFrom reshape2 melt
#' @importFrom plyr rbind.fill
#' @importFrom stats formula predict
#' @importFrom ggplot2 ggplot aes geom_col geom_line geom_point facet_wrap labs theme_bw
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords ML
#' @export
#' @examples
#' infert_formula <- as.formula(factor(case) ~ age + parity + education + spontaneous + induced)
#' boston_formula <- as.formula(paste("medv ~", paste(names(MASS::Boston)[1:13], collapse = " + ")))
#' train_test_classification <- rwf::k_fold(df = infert, model_formula = infert_formula)
#' train_test_regression <- rwf::k_fold(df = MASS::Boston, model_formula = boston_formula)
#' rf_classification <- randomForest::randomForest(
#'   formula = infert_formula,
#'   data = train_test_classification$f$train$f1,
#'   xtest = train_test_classification$f$x_test$f1,
#'   ytest = factor(train_test_classification$f$y_test$f1),
#'   ntree = 200,
#'   mtry = 5,
#'   na.action = "na.exclude",
#'   proximity = TRUE,
#'   importance = TRUE,
#'   localImp = TRUE,
#'   do.trace = TRUE,
#'   keep.forest = TRUE,
#'   keep.inbag = TRUE
#' )
#' rf_regression <- randomForest::randomForest(
#'   formula = boston_formula,
#'   data = train_test_regression$f$train$f1,
#'   xtest = data.frame(train_test_regression$f$x_test$f1),
#'   ytest = train_test_regression$f$y_test$f1,
#'   ntree = 200,
#'   mtry = 5,
#'   na.action = "na.exclude",
#'   proximity = TRUE,
#'   importance = TRUE,
#'   localImp = TRUE,
#'   do.trace = TRUE,
#'   keep.forest = TRUE,
#'   keep.inbag = TRUE
#' )
#' report_random_forest(
#'   model = rf_classification,
#'   validation_data = train_test_classification$f$test$f1,
#'   file = file.path(tempdir(), "Classification")
#' )
#' report_random_forest(
#'   model = rf_regression,
#'   validation_data = train_test_regression$f$test$f1,
#'   file = file.path(tempdir(), "Regression")
#' )
report_random_forest <- function(model, validation_data, file = NULL, w = 10, h = 10, base_size = 10, fast = TRUE) {
  value <- Factor <- Tree <- Measure <- Names <- NULL
  margin_plot <- list()
  variable_names <- all.vars(stats::formula(model$call))
  observed <- validation_data[, variable_names[1]]
  predicted <- stats::predict(model, validation_data)
  confusion_matrix <- NULL
  # classification only: a regression forest has no confusion matrix
  if (model$type == "classification") {
    observed <- factor(observed, levels = levels(predicted))
    confusion_matrix <- confusion_matrix_percent(observed = observed, predicted = predicted)
  }
  importance <- data.frame(model$importance, SD = model$importanceSD)
  ##########################################################################################
  importance <- data.frame(model$importance)
  # randomForest's own names: %IncMSE and IncNodePurity for regression, MeanDecreaseAccuracy and MeanDecreaseGini for classification
  importance_data <- data.frame(Factor = row.names(importance), model$importance, check.names = FALSE)
  importance_data$Factor <- factor(importance_data$Factor, levels = importance_data$Factor[order(importance_data[[ncol(importance_data)]])])
  importance_data <- reshape2::melt(importance_data, id.vars = "Factor")
  # one panel per measure: their scales differ by orders of magnitude
  importance_plot <- ggplot2::ggplot(data = importance_data, ggplot2::aes(x = value, y = Factor)) +
    ggplot2::geom_col(colour = "white") +
    ggplot2::facet_wrap(~variable, scales = "free_x") +
    ggplot2::labs(x = "Importance", y = "Predictor", title = "Importance Plot") +
    ggplot2::theme_bw(base_size = base_size)
  ##########################################################################################
  if (model$type == "classification") {
    error <- reshape2::melt(data.frame(Tree = factor(1:nrow(model$err.rate)), model$err.rate), id.vars = "Tree", variable.name = "Measure")
    names(error)[2] <- "Measure"
    error_plot <- ggplot2::ggplot(data = error, ggplot2::aes(y = value, x = as.numeric(Tree), color = Measure)) +
      ggplot2::geom_line(linewidth = 1) +
      ggplot2::labs(x = "Trees", y = "", title = "Classification Error Rate") +
      ggplot2::theme_bw(base_size = base_size)
    ##########################################################################################
    margin_data <- randomForest::margin(model)
    margin_data <- data.frame(Factor = row.names(as.matrix(margin_data)), value = matrix(margin_data), row.names = NULL)
    margin_data <- data.frame(Names = row.names(margin_data), margin_data, row.names = NULL)
    margin_data$Names <- factor(margin_data$Names, levels = margin_data[order(margin_data$value), "Names"])
    margin_plot <- ggplot2::ggplot(data = margin_data, ggplot2::aes(y = value, x = as.numeric(Names), color = Factor)) +
      ggplot2::geom_point() +
      ggplot2::labs(x = "index", y = "", title = "Margin Plot") +
      ggplot2::theme_bw(base_size = base_size)
    ##########################################################################################
    confusion_matrix_model <- plyr::rbind.fill(data.frame(type = "Train", Category = row.names(model$confusion), model$confusion, check.names = FALSE), data.frame(type = "Test", Category = row.names(model$test$confusion), model$test$confusion, check.names = FALSE))
    importance <- importance[order(importance$MeanDecreaseGini), ]
    outliers <- randomForest::outlier(model)
    error <- data.frame(Error.Rate = model$err.rate)
    model_description <- data.frame(Model = t(data.frame(type = model$type, Tree_Number = model$ntree, M_Try = model$mtry, Max_Categories = model$forest$maxcat, Nodes = model$forest$nrnodes, Forest_Tree_Number = model$forest$ntree, Forest_Class_Number = model$forest$nclass, Call = str_replace_all(string = toString(deparse(model$call)), pattern = fixed(pattern = " "), replacement = ""), stringsAsFactors = FALSE)))
  }
  if (model$type == "regression") {
    error <- data.frame(Tree = factor(1:length(model$mse)), Mean.Square.Error = model$mse, Pseudo.R.Squared = model$rsq)
    error <- reshape2::melt(error, id.vars = "Tree", measure.vars = c("Pseudo.R.Squared", "Mean.Square.Error"), variable.name = "Measure")
    names(error)[2] <- "Measure"
    error$Measure <- gsub(".", " ", error$Measure, fixed = TRUE)
    error_plot <- ggplot2::ggplot(data = error, ggplot2::aes(y = value, x = as.numeric(Tree), group = Measure, color = Measure)) +
      ggplot2::geom_line(linewidth = 1) +
      ggplot2::facet_wrap(~Measure, ncol = 1, scales = "free_y") +
      ggplot2::labs(x = "Trees", y = "", title = "Regression Error Rate") +
      ggplot2::theme_bw(base_size = base_size)
    ##########################################################################################
    outliers <- confusion_matrix_model <- data.frame()
    error <- data.frame(MSE = model$mse, RSQ = model$rsq)
    model_description <- data.frame(Model = t(data.frame(type = model$type, Tree_Number = model$ntree, M_Try = model$mtry, Nodes = model$forest$nrnodes, Forest_Tree_Number = model$forest$ntree, Call = str_replace_all(string = toString(deparse(model$call)), pattern = fixed(pattern = " "), replacement = ""), stringsAsFactors = FALSE)))
  }
  result <- list(model_description = model_description, confusion_matrix = confusion_matrix, confusion_matrix_model = confusion_matrix_model, importance = importance, outliers = outliers, error = error)
  report_pdf(plotlist = list(error_plot, importance_plot, margin_plot), file = file, print_plot = TRUE)
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    if (model$type == "classification") {
      excel_confusion_matrix(df = confusion_matrix, workbook = wb)
    }
    if (!fast) {
      excel_critical_value(df = result$error, workbook = wb, sheet = "ERROR", numFmt = "#0.00")
    }
    excel_critical_value(df = result$importance, workbook = wb, sheet = "IMPORTANCE", numFmt = "#0.00")
    excel_critical_value(df = result$model_description, workbook = wb, sheet = "MODEL DESCRIPTION", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  return(result)
}
##########################################################################################
# NOTES
##########################################################################################
# model.tree<-party::ctree(factor(Survived)~Pclass+Sex+Age+SibSp+Parch+Fare+Embarked,data=mydata[train,])
# c.forest<-party::cforest(factor(Survived)~Pclass+Sex+Age+SibSp+Parch+Fare+Embarked,data=mydata[train,])
# plot(model.tree)
# model<-rf_regression
# model<-rf_classification
# plot(model)
# varImpPlot(model)
# treesize(model)
# varUsed(model)
# getTree(model)
# margin(model)
# plot(margin(model))
# MDSplot(model,train$Survived,pch=as.numeric(train$Survived))
##########################################################################################
# CLASSIFICATION OUTPUT
##########################################################################################
# rf_classification$call
# rf_classification$type
# rf_classification$predicted
# rf_classification$err.rate
# rf_classification$confusion
# rf_classification$votes
# rf_classification$oob.times
# rf_classification$classes
# rf_classification$importance
# rf_classification$importanceSD
# rf_classification$localImportance
# rf_classification$proximity
# rf_classification$ntree
# rf_classification$mtry
# rf_classification$forest$ndbigtree
# rf_classification$forest$nodestatus
# rf_classification$forest$bestvar
# rf_classification$forest$treemap
# rf_classification$forest$nodepred
# rf_classification$forest$xbestsplit
# rf_classification$forest$pid
# rf_classification$forest$cutoff
# rf_classification$forest$ncat
# rf_classification$forest$maxcat
# rf_classification$forest$nrnodes
# rf_classification$forest$ntree
# rf_classification$forest$nclass
# rf_classification$forest$xlevels
# rf_classification$y
# rf_classification$test$predicted
# rf_classification$test$err.rate
# rf_classification$test$confusion
# rf_classification$test$votes
# rf_classification$test$proximity
# rf_classification$inbag
# rf_classification$terms
# rf_classification$na.action
##########################################################################################
# REGRESSION OUTPUT
##########################################################################################
# rf_regression$call
# rf_regression$type
# rf_regression$predicted
# rf_regression$mse
# rf_regression$rsq
# rf_regression$oob.times
# rf_regression$importance
# rf_regression$importanceSD
# rf_regression$localImportance
# rf_regression$proximity
# rf_regression$ntree
# rf_regression$mtry
# rf_regression$forest$ndbigtree
# rf_regression$forest$nodestatus
# rf_regression$forest$leftDaughter
# rf_regression$forest$rightDaughter
# rf_regression$forest$nodepred
# rf_regression$forest$bestvar
# rf_regression$forest$xbestsplit
# rf_regression$forest$ncat
# rf_regression$forest$nrnodes
# rf_regression$forest$ntree
# rf_regression$forest$xlevels
# rf_regression$coefs
# rf_regression$y
# rf_regression$test
# rf_regression$test$predicted
# rf_regression$test$mse
# rf_regression$test$rsq
# rf_regression$test$proximity
# rf_regression$inbag
# rf_regression$terms
