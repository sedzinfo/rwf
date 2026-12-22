##########################################################################################
# DECISION TREE
##########################################################################################
#' @title Report for rpart::rpart
#' @description Reports a decision tree from \code{rpart::rpart}: it prunes the tree at the complexity with the lowest cross-validated error, and reports its nodes, complexity table, settings, splits, variable importance and predictions on the training data, and writes plots to a PDF file and tables to an Excel file.
#' @param model object from rpart::rpart
#' @param file output filename, without extension
#' @param w width of pdf file
#' @param h height of pdf file
#' @param base_size base font size
#' @param fast if TRUE the predictions on the training data are not written to the Excel file
#' @return list of the nodes of the pruned tree (\code{frame}), the complexity table (\code{cp}), the control settings (\code{parameters}), the splits (\code{splits}), the variable importance (\code{importance}), \code{ordered}, the call (\code{call}) and the observed and predicted values of the training cases (\code{data})
#' @importFrom rpart prune plotcp rsq.rpart
#' @importFrom rpart.plot rpart.plot
#' @importFrom reshape2 melt
#' @importFrom ggplot2 ggplot aes geom_bar geom_line geom_point labs theme_bw scale_x_discrete coord_flip
#' @importFrom grDevices cairo_pdf dev.off
#' @importFrom graphics par
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords ML
#' @export
#' @examples
#' titanic_formula <- formula(factor(survived) ~ pclass + sex + age + sibsp)
#' train_test_classification <- rwf::k_fold(df = rwf::df_titanic, model_formula = titanic_formula, k = 12)
#' rtree_classification <- rpart::rpart(titanic_formula, train_test_classification$f$train$f1)
#' report_rtree(model = rtree_classification, file = file.path(tempdir(), "Classification"), fast = FALSE)
#' boston_formula <- formula(medv ~ crim + zn + indus + chas + nox + rm + age + dis + rad + tax + ptratio + black + lstat)
#' train_test_regression <- rwf::k_fold(df = MASS::Boston, model_formula = boston_formula)
#' rtree_regression <- rpart::rpart(boston_formula, train_test_regression$f$train$f1, model = TRUE, x = TRUE, y = TRUE)
#' report_rtree(model = rtree_regression, file = file.path(tempdir(), "Regression"), fast = FALSE)
report_rtree <- function(model, file = "rpart_rtree", w = 10, h = 10, base_size = 10, fast = TRUE) {
  Split <- value <- Metric <- NULL
  result <- data.frame(model$cptable)
  result$nsplit <- factor(result$nsplit + 1)
  minimun_size <- as.numeric(as.character(result[which.min(result[, "xerror"]), "nsplit"]))
  initial_model <- model
  model <- rpart::prune(model, cp = model$cptable[which.min(model$cptable[, "xerror"]), "CP"])
  ##########################################################################################
  importance <- model$variable.importance
  importance <- data.frame(names = names(importance), importance = importance)
  importance$names <- factor(importance$names, levels = rev(as.character(importance$names)))
  plot_importance <- ggplot2::ggplot(importance, ggplot2::aes(x = names, y = importance)) +
    ggplot2::geom_bar(stat = "identity") +
    ggplot2::labs(title = "Importance Plot", y = "Relative Influence", x = "Predictor") +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::scale_x_discrete(limits = rev(levels(names))) +
    ggplot2::coord_flip()
  ##########################################################################################
  graphics::par(mfrow = c(2, 2))
  rpart::plotcp(model)
  rpart::rsq.rpart(model)
  graphics::par(mfrow = c(1, 1))
  error <- data.frame(model$cptable)
  error$nsplit <- factor(error$nsplit + 1)
  tree_size <- error[which.min(error[, "xerror"]), "nsplit"]
  error <- reshape2::melt(error, id.vars = "nsplit")
  names(error) <- c("Split", "Metric", "value")
  plot_prune <- ggplot2::ggplot(error, ggplot2::aes(x = Split, y = value, color = Metric)) +
    ggplot2::geom_line(ggplot2::aes(group = Metric)) +
    ggplot2::geom_point() +
    ggplot2::labs(title = paste("Error Plot", "Suggested Size:", tree_size), y = "Metric value", x = "Size of Tree") +
    ggplot2::theme_bw(base_size = base_size)
  ##########################################################################################
  grDevices::cairo_pdf(invisible(paste0(file, ".pdf")), onefile = TRUE, width = w, height = h)
  graphics::par(mfrow = c(2, 2))
  rpart::plotcp(model)
  rpart::rsq.rpart(model)
  graphics::par(mfrow = c(1, 1))
  rpart.plot::rpart.plot(model, type = 1)
  plot_importance
  plot_prune
  grDevices::dev.off()

  graphics::par(mfrow = c(2, 2))
  print(rpart::plotcp(model))
  print(rpart::rsq.rpart(model))
  graphics::par(mfrow = c(1, 1))
  print(rpart.plot::rpart.plot(model, type = 1))
  print(plot_importance)
  print(plot_prune)

  frame <- data.frame(model$frame)
  cp <- data.frame(model$cptable)
  parameters <- data.frame(parameters = unlist(model$control))
  splits <- data.frame(name = row.names(model$splits), model$splits, row.names = NULL)
  importance <- data.frame(importance = model$variable.importance)
  ordered <- data.frame(ordered = model$ordered)
  # observed and predicted values of the training cases, from model$y and the fitted tree:
  # model$x and model$model exist only when rpart() was called with x = TRUE or model = TRUE
  if (model$method == "class") {
    data <- data.frame(observed = attr(model, "ylevels")[model$y], predicted = predict(model, type = "class"))
  } else {
    data <- data.frame(observed = model$y, predicted = predict(model))
  }
  call <- data.frame(call = call_to_string(model = model))
  result <- list(frame = frame, cp = cp, parameters = parameters, splits = splits, importance = importance, ordered = ordered, call = call, data = data)

  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(df = result$frame, workbook = wb, sheet = "Frame", numFmt = "#0.00")
    excel_critical_value(df = result$cp, workbook = wb, sheet = "CP", numFmt = "#0.0000")
    excel_critical_value(df = result$parameters, workbook = wb, sheet = "Parameters", numFmt = "#0.00")
    excel_critical_value(df = result$splits, workbook = wb, sheet = "Splits", numFmt = "#0.00")
    excel_critical_value(df = result$importance, workbook = wb, sheet = "Importance", numFmt = "#0.00")
    excel_critical_value(df = result$ordered, workbook = wb, sheet = "Ordered", numFmt = "#0.00")
    if (!fast) {
      excel_critical_value(df = result$data, workbook = wb, sheet = "Predict", numFmt = "#0.00")
    }
    excel_critical_value(df = result$call, workbook = wb, sheet = "Call", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  return(result)
}
##########################################################################################
# NOTES
##########################################################################################
# rtree_classification$frame
# rtree_classification$where
# rtree_classification$call
# rtree_classification$terms
# rtree_classification$cptable
# rtree_classification$method
# rtree_classification$parms$prior
# rtree_classification$parms$loss
# rtree_classification$parms$split
# rtree_classification$control
# rtree_classification$functions
# rtree_classification$numresp
# rtree_classification$splits
# rtree_classification$csplit
# rtree_classification$variable.importance
# rtree_classification$y
# rtree_regression$x
# rtree_regression$model
# rtree_classification$ordered
# rtree_regression$frame
# rtree_regression$where
# rtree_regression$call
# rtree_regression$terms
# rtree_regression$cptable
# rtree_regression$method
# rtree_regression$parms
# rtree_regression$control
# rtree_regression$functions
# rtree_regression$numresp
# rtree_regression$splits
# rtree_regression$variable.importance
# rtree_regression$y
# rtree_regression$x
# rtree_regression$model
# rtree_regression$ordered
