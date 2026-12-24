##########################################################################################
# DECISION TREE
##########################################################################################
# iris_formula<-as.formula(factor(Species)~Sepal.Width+Petal.Length)
# rtree_iris<-tree::tree(iris_formula,iris,x=TRUE,y=TRUE)
# report_rtree(rtree_iris,file="Classification")
# report_tree_tree(rtree_iris,iris)

# library(rattle)
# plot(rtree_iris)
# text(rtree_iris)
# rattle::fancyRpartPlot(rpart::rpart(iris_formula,iris,model=TRUE,x=TRUE,y=TRUE),main="",sub="",caption="",type=4,box.palette=0)

# titanic_formula<-formula(factor(survived) ~ pclass + sex + age + sibsp)
# rtree_titanic<-tree::tree(titanic_formula,df_titanic,x=TRUE,y=TRUE)
# rattle::fancyRpartPlot(rpart::rpart(titanic_formula,df_titanic,model=TRUE,x=TRUE,y=TRUE),main="",sub="",caption="",type=4,box.palette=0)
#' @title Report a decision tree
#' @description Reports a decision tree from \code{tree::tree}: it prunes the tree to the size with the lowest cross-validated deviance, and reports the pruned tree, its deviance by size and, for classification, a confusion matrix per class on the validation data, and writes plots to a PDF file and tables to an Excel file.
#' @param model object from tree::tree, fitted with \code{x = TRUE} and \code{y = TRUE}
#' @param validation_data data frame to predict, with the columns of the training data
#' @param file output filename, without extension; no Excel file when \code{""}
#' @param w width of pdf file
#' @param h height of pdf file
#' @param base_size base font size
#' @param fast if TRUE error values are not saved in output
#' @return list of the summary of the pruned tree (\code{model_summary}), the confusion matrices of each class against the others on \code{validation_data} (\code{confusion_matrix}, empty for regression), the nodes of the tree (\code{tree_description}), the node, outcome, predictors and weights of each training case (\code{wcw}), the terms (\code{terms}), \code{correlation} and the residuals of a regression tree (\code{residuals})
#' @importFrom tree cv.tree prune.misclass prune.tree
#' @importFrom plyr rbind.fill
#' @importFrom stats formula predict
#' @importFrom ggplot2 ggplot aes geom_line geom_point labs theme_bw scale_x_continuous
#' @importFrom grDevices cairo_pdf dev.off
#' @importFrom graphics text
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords ML
#' @export
#' @examples
#' infert_formula <- as.formula(factor(case) ~ age + parity + education + spontaneous + induced)
#' boston_formula <- as.formula(paste("medv ~", paste(names(MASS::Boston)[1:13], collapse = " + ")))
#' train_test_classification <- rwf::k_fold(df = infert, model_formula = infert_formula)
#' train_test_regression <- rwf::k_fold(df = MASS::Boston, model_formula = boston_formula)
#' train_test_classification <- rwf::k_fold(
#'   df = infert,
#'   model_formula = infert_formula
#' )
#' train_test_regression <- rwf::k_fold(
#'   df = MASS::Boston,
#'   model_formula = boston_formula
#' )
#' tree_classification <- tree::tree(
#'   formula = infert_formula,
#'   data = train_test_classification$f$train$f1,
#'   x = TRUE,
#'   y = TRUE,
#'   wts = TRUE
#' )
#' tree_regression <- tree::tree(
#'   formula = boston_formula,
#'   data = train_test_regression$f$train$f1,
#'   x = TRUE,
#'   y = TRUE,
#'   wts = TRUE
#' )
#' report_tree_tree(
#'   model = tree_classification,
#'   validation_data = train_test_classification$f$test$f1,
#'   file = file.path(tempdir(), "Classification")
#' )
#' report_tree_tree(
#'   model = tree_regression,
#'   validation_data = train_test_regression$f$test$f1,
#'   file = file.path(tempdir(), "Regression")
#' )
report_tree_tree <- function(model, validation_data, file = "tree", w = 10, h = 10, base_size = 10, fast = TRUE) {
  Deviance <- K <- Tree.Size <- NULL
  initial_model <- model
  confusion_matrix <- data.frame()
  if (unclass(summary(model))$type == "\nClassification tree:\n") {
    # a bare name: cv.tree() deparses FUN and finds it in the tree namespace
    cv_tree <- tree::cv.tree(model, FUN = prune.misclass)
  }
  if (unclass(summary(model))$type == "\nRegression tree:\n") {
    cv_tree <- tree::cv.tree(model)
  }
  result <- data.frame(Tree.Size = cv_tree$size, Deviance = cv_tree$dev, K = cv_tree$k)
  result <- remove_nc(df = result, value = NA)
  minimun_size <- min(result[result$Deviance %in% min(result$Deviance), ]$Tree.Size)
  result <- list(result = result, minimun_size = minimun_size)
  if (unclass(summary(model))$type == "\nClassification tree:\n") {
    model <- tree::prune.tree(model, best = result$minimun_size, method = "misclass")
  }
  if (unclass(summary(model))$type == "\nRegression tree:\n") {
    model <- tree::prune.tree(model, best = result$minimun_size)
  }

  variable_names <- all.vars(stats::formula(initial_model$call))
  confusion <- correlation <- residuals <- data.frame()
  plots <- confusion_performance <- list()

  tree_description <- data.frame(model$frame)
  model_call <- data.frame(call = str_replace_all(string = toString(deparse(model$call)), pattern = fixed(pattern = " "), replacement = ""))
  wcw <- data.frame(Where = model$where, Outcome = model$y, Predictor = data.frame(model$x), Weights = model$weights)
  observed <- validation_data[, variable_names[1]]
  predicted <- stats::predict(model, validation_data)

  if (unclass(summary(model))$type == "\nClassification tree:\n") {
    for (i in 1:ncol(predicted)) {
      # column i is the probability of class i: compare it with "observed is class i"
      observed_i <- as.numeric(observed == colnames(predicted)[i])
      plots[[paste0("performance_", i)]] <- result_confusion_performance(observed = observed_i, predicted = predicted[, i])
      plots[[paste0("separability_", i)]] <- plot_separability(observed = observed_i, predicted = predicted[, i])
      cm <- confusion_matrix_percent(observed = observed_i, predicted = ifelse(predicted[, i] > mean(plots[[paste0("performance_", i)]]$cut), 1, 0))
      plots[[paste0("confusion_", i)]] <- plot_confusion(observed = observed_i, predicted = ifelse(predicted[, i] > mean(plots[[paste0("performance_", i)]]$cut), 1, 0))
      cm <- data.frame(observed = row.names(cm), cm, check.names = FALSE)
      confusion_matrix <- plyr::rbind.fill(confusion_matrix, cm)
    }
  }
  ##########################################################################################
  result_df <- result$result
  result_k <- result_df[!result_df$K %in% NA, ]
  plots$error_size <- ggplot2::ggplot(data = result_k, ggplot2::aes(y = Deviance, x = K)) +
    ggplot2::geom_line(linewidth = base_size / 10) +
    ggplot2::geom_point(size = base_size / 2) +
    ggplot2::labs(title = "Error", x = "K", y = "Deviance") +
    ggplot2::theme_bw(base_size = base_size)
  plots$error_k <- ggplot2::ggplot(data = result_df, ggplot2::aes(y = Deviance, x = Tree.Size)) +
    ggplot2::geom_line(linewidth = base_size / 10) +
    ggplot2::geom_point(size = base_size / 2) +
    ggplot2::labs(title = "Error", x = "Tree Size", y = "Deviance") +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::scale_x_continuous(breaks = result$result$Tree.Size)
  ##########################################################################################
  if (unclass(summary(model))$type == "\nRegression tree:\n") {
    residuals <- data.frame(Residuals = unclass(summary(model))$residuals)
  }
  plots$regression <- plot_scatterplot(df = data.frame(observed, predicted))
  result <- list(model_summary = summary(model), confusion_matrix = confusion_matrix, tree_description = tree_description, wcw = wcw, terms = model$terms, correlation = correlation, residuals = residuals)

  grDevices::cairo_pdf(invisible(paste0(file, ".pdf")), onefile = TRUE, width = w, height = h)
  plot(initial_model)
  graphics::text(initial_model)
  plot(model)
  graphics::text(model)
  print(plots)
  grDevices::dev.off()

  if (!file == "") {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    if (unclass(summary(model))$type == "\nClassification tree:\n") {
      excel_critical_value(df = confusion_matrix, workbook = wb, sheet = "Confusion matrix")
    }
    if (unclass(summary(model))$type == "\nRegression tree:\n") {
      excel_critical_value(df = residuals, workbook = wb, sheet = "Residuals", numFmt = "#0.00")
    }
    excel_critical_value(df = tree_description, workbook = wb, sheet = "Tree", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  return(result)
}
##########################################################################################
# NOTES
##########################################################################################
# tree<-rpart::rpart(formula(model$call),mydata,subset=train)
# rpart.plot::prp(tree)
# rpart.plot::rpart.plot(tree)
# plot_tree(model)
# plot_tree(prune_tree)
##########################################################################################
# CLASSIFICATION OUTPUT
##########################################################################################
# tree_classification$frame
# tree_classification$where
# tree_classification$terms
# tree_classification$call
# tree_classification$x
# tree_classification$y
# tree_classification$weights
##########################################################################################
# REGRESSION OUTPUT
##########################################################################################
# tree_regression$frame
# tree_regression$where
# tree_regression$terms
# tree_regression$call
# tree_regression$x
# tree_regression$y
# tree_regression$weights
