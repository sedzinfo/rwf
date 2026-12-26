##########################################################################################
# PLOT ROC
##########################################################################################
#' @title Plot ROC curves
#' @description Plots the receiver operating characteristic (ROC) curve of predicted probabilities for a binary outcome, once with each class as the case.
#' @param observed vector of observed outcomes with two classes
#' @param predicted vector of predicted probabilities of the class that comes last when the classes are sorted, such as 1 of 0 and 1, or the second level of a factor
#' @param base_size base font size of the plots
#' @param title text added after "ROC" in the titles of the plots
#' @return list of two ggplot objects named "control, case" by their classes, one with each class as the case; they are printed, and the list is returned invisibly
#' @importFrom pROC roc ggroc
#' @importFrom ggplot2 geom_abline labs theme_bw coord_fixed
#' @importFrom stats complete.cases
#' @keywords functions
#' @export
#' @details
#' The ROC curve plots the true positive rate (sensitivity) against the false positive rate (1 - specificity) at each cut point \eqn{t} of the predicted probabilities \eqn{\hat{p}}. With the class that \code{predicted} is for as the case:
#' \deqn{TPR(t) = P(\hat{p} \ge t \mid case), \quad FPR(t) = P(\hat{p} \ge t \mid control)}
#' The area under the curve (AUC) is the probability that a case gets a higher prediction than a control, ties counting half. With \eqn{n_1} cases \eqn{i} and \eqn{n_0} controls \eqn{j}:
#' \deqn{AUC = \frac{1}{n_1 n_0} \sum_{i=1}^{n_1} \sum_{j=1}^{n_0} \psi(\hat{p}_i, \hat{p}_j)}
#' where \eqn{\psi(a, b)} is 1 when \eqn{a > b}, 1/2 when \eqn{a = b} and 0 when \eqn{a < b}. The 95\% confidence interval of the AUC is DeLong's, as \code{pROC::ci.auc()} computes it:
#' \deqn{AUC \pm z_{0.975} \sqrt{\frac{S_1}{n_1} + \frac{S_0}{n_0}}}
#' \deqn{S_1 = \frac{1}{n_1 - 1} \sum_{i=1}^{n_1} (V_i - AUC)^2, \quad V_i = \frac{1}{n_0} \sum_{j=1}^{n_0} \psi(\hat{p}_i, \hat{p}_j)}
#' \deqn{S_0 = \frac{1}{n_0 - 1} \sum_{j=1}^{n_0} (V_j - AUC)^2, \quad V_j = \frac{1}{n_1} \sum_{i=1}^{n_1} \psi(\hat{p}_i, \hat{p}_j)}
#' Its limits are kept between 0 and 1. With one case or one control there is no interval (NA).
#'
#' The direction follows from \code{predicted}: with the class that comes last as the case, the cases should get the higher predictions (direction "<"); with the other class as the case, the controls should (direction ">"). Both plots show the same AUC, and their curves are mirror images. Predictions that point the wrong way show an AUC below 50\%; the automatic direction of \code{pROC::roc()} would turn them around and show more than 50\%.
#'
#' Rows where \code{observed} or \code{predicted} is missing are left out, and Observations in the caption counts the others.
#' @examples
#' # Example with random observed and predicted values
#' observed <- rbinom(n = 100, size = 1, prob = 0.5)
#' predicted <- runif(n = 100)
#' plot_roc(observed = observed, predicted = predicted)
#'
#' # Example with generated correlation matrix
#' df1 <- data.frame(matrix(0.999, ncol = 2, nrow = 2))
#' correlation_matrix <- as.matrix(df1)
#' diag(correlation_matrix) <- 1
#' df1 <- generate_correlation_matrix(
#'   correlation_matrix = correlation_matrix,
#'   nrows = 1000
#' )
#' df1$X1 <- ifelse(abs(df1$X1) < 1, 0, 1)
#' df1$X2 <- abs(df1$X2)
#' df1$X2 <- (df1$X2 - min(df1$X2)) / (max(df1$X2) - min(df1$X2))
#' plot_roc(observed = round(abs(df1$X1), 0), predicted = abs(df1$X2))
#'
#' # The same predictions turned around: the AUC is below one half
#' plot_roc(observed = round(abs(df1$X1), 0), predicted = 1 - abs(df1$X2))
plot_roc <- function(observed, predicted, base_size = 10, title = "") {
  classes <- sort(unique(observed))
  if (length(classes) != 2) {
    stop("observed needs two classes, not ", length(classes))
  }
  observations <- sum(stats::complete.cases(observed, predicted))
  # predicted is the probability of the last class, so the direction is known; pROC's automatic
  # direction would turn predictions that point the wrong way around. With the first class as
  # the case the controls are higher (">"), with the last class as the case the cases are ("<")
  roc_case_first <- pROC::roc(observed, predicted, levels = rev(classes), direction = ">", ci = TRUE, quiet = TRUE)
  roc_case_last <- pROC::roc(observed, predicted, levels = classes, direction = "<", ci = TRUE, quiet = TRUE)
  plot_curve <- function(rco) {
    auc <- round(as.numeric(rco$auc) * 100, 2)
    ci <- round(as.numeric(rco$ci) * 100, 2)
    plot <- pROC::ggroc(rco, alpha = 0.5) +
      ggplot2::geom_abline(intercept = 1, slope = 1) +
      ggplot2::labs(
        title = paste("ROC", title),
        caption = paste0(
          "Observations:", observations,
          "\nAUC:", auc, "%",
          "\n95% CI:", ci[1], "% to ", ci[3], "%",
          "\nControl Level:", as.character(rco$levels[1]),
          "\nDirection:", rco$direction
        )
      ) +
      ggplot2::theme_bw(base_size = base_size) +
      ggplot2::coord_fixed()
    return(plot)
  }
  result <- list()
  result[[toString(roc_case_first$levels)]] <- plot_curve(rco = roc_case_first)
  result[[toString(roc_case_last$levels)]] <- plot_curve(rco = roc_case_last)
  invisible(lapply(result, print))
  return(invisible(result))
}
##########################################################################################
# PLOT SEPARABILITY
##########################################################################################
#' @title Plot separability
#' @description This function creates a separability plot showing the density distribution of predicted probabilities for different observed categories.
#' @param observed Vector of observed outcomes. This can be numeric or factor values representing the true class labels.
#' @param predicted Vector of predicted outcome probabilities. This should have the same length as the observed vector and represent the predicted probabilities.
#' @param base_size Integer value representing the base font size for the plot. Defaults to 10.
#' @param title String representing the title of the plot. Defaults to an empty string.
#' @return ggplot object
#' @keywords functions
#' @export
#' @details
#' This function generates a separability plot using ggplot2. It shows the density distribution of predicted probabilities for different observed categories.
#' The plot helps to visualize how well the predicted probabilities separate the different observed categories.
#'
#' The plot includes the following components:
#' \itemize{
#'   \item Density curves for each observed category, representing the distribution of predicted probabilities.
#'   \item A legend indicating the observed categories.
#'   \item The total number of observations is included in the plot caption.
#' }
#' @examples
#' # Example with numeric class labels
#' df1 <- data.frame(matrix(.999, ncol = 2, nrow = 2))
#' correlation_matrix <- as.matrix(df1)
#' diag(correlation_matrix) <- 1
#' df1 <- generate_correlation_matrix(correlation_matrix, nrows = 1000)
#' df1$X1 <- ifelse(abs(df1$X1) < 1, 0, 1)
#' df1$X2 <- abs(df1$X2)
#' df1$X2 <- (df1$X2 - min(df1$X2)) / (max(df1$X2) - min(df1$X2))
#' plot_separability(observed = round(abs(df1$X1), 0), predicted = abs(df1$X2))
plot_separability <- function(observed, predicted, base_size = 10, title = "") {
  df <- data.frame(observed = as.factor(observed), predicted = predicted)
  plot <- ggplot(df, aes(x = predicted, color = factor(observed))) +
    geom_density(linewidth = 1) +
    labs(
      title = paste("Predicted proportion vs Observed category", title),
      color = "observed",
      caption = paste0("Observations:", nrow(df))
    ) +
    theme_bw(base_size = base_size)
  return(plot)
}
##########################################################################################
# PLOT CONFUSION PERFORMANCE
##########################################################################################
#' @title Plot performance of confusion matrix for different cut off points
#' @description This function generates a plot to visualize the performance of a confusion matrix at various cut-off points.
#' It evaluates the proportion of correct classifications and identifies the optimal cut-off point.
#' @inheritParams plot_roc
#' @param step Numeric value representing the stepping for tested cut values. Defaults to 0.1.
#' @return list with
#' \describe{
#'   \item{plot_performance}{ggplot object of the proportion correct at each cut point}
#'   \item{cut_performance}{data frame of the proportion correct at each cut point}
#'   \item{cut}{the cut point with the highest mean proportion correct}
#'   \item{confusion_matrix}{the confusion matrix at that cut point, from \code{confusion_matrix_percent}}
#' }
#' @importFrom plyr rbind.fill
#' @importFrom reshape2 melt
#' @keywords functions
#' @export
#' @details
#' This function evaluates the performance of a confusion matrix at different cut-off points. It iterates through a range of cut-off points,
#' calculates the confusion matrix,and evaluates the proportion of correct classifications for each cut-off.
#'
#' The function generates a plot that includes:
#' \itemize{
#'   \item The proportion of correct classifications for different cut-off points.
#'   \item Vertical lines indicating the optimal cut-off point.
#'   \item A legend representing different performance metrics.
#'   \item A caption showing the number of observations and the optimal cut-off point.
#' }
#'
#' The function returns a list containing the plot,the data frame with cut-off performance,the optimal cut-off point,
#' and the confusion matrix at the optimal cut-off.
#' @examples
#' # Example with numeric class labels
#' df <- data.frame(matrix(.999, ncol = 2, nrow = 2))
#' correlation_matrix <- as.matrix(df)
#' diag(correlation_matrix) <- 1
#' df <- generate_correlation_matrix(correlation_matrix, nrows = 1000)
#' df$X1 <- ifelse(abs(df$X1) < 1, 0, 1)
#' df$X2 <- abs(df$X2)
#' df$X2 <- (df$X2 - min(df$X2)) / (max(df$X2) - min(df$X2))
#' result_confusion_performance(
#'   observed = round(abs(df$X1), 0),
#'   predicted = abs(df$X2),
#'   step = 0.01
#' )
result_confusion_performance <- function(observed, predicted, step = .1, base_size = 10, title = "") {
  cut_point <- value <- variable <- NULL
  df_cut_performance <- data.frame()
  min_predicted <- min(predicted, na.rm = TRUE)
  max_predicted <- max(predicted, na.rm = TRUE)
  for (i in seq(min_predicted, max_predicted, by = step)) {
    confusion(observed = observed, predicted = ifelse(predicted > i, 1, 0))
    cmatrix <- confusion_matrix_percent(observed = observed, predicted = ifelse(predicted > i, 1, 0))
    column_proportion <- data.frame(Column_Observed = t(as.numeric(cmatrix[1:(nrow(cmatrix) - 2), length(cmatrix)])))
    row_proportion <- data.frame(Row_Predicted = t(as.numeric(cmatrix[nrow(cmatrix), 1:(length(cmatrix) - 2)])))
    overall <- as.numeric(cmatrix[nrow(cmatrix), length(cmatrix)])
    result <- data.frame(cut_point = i, Overall = overall, column_proportion, row_proportion)
    df_cut_performance <- plyr::rbind.fill(df_cut_performance, result)
  }
  cp <- reshape2::melt(df_cut_performance, id.vars = "cut_point")
  df_cut_performance$Mean_proportion <- rowMeans(df_cut_performance[, 3:length(df_cut_performance)], na.rm = TRUE)
  mcp <- df_cut_performance[df_cut_performance$Mean_proportion %in% max(df_cut_performance$Mean_proportion), "cut_point"]
  cmatrix <- confusion(observed = observed, predicted = ifelse(predicted > mean(mcp, na.rm = TRUE), 1, 0))
  cmatrixp <- confusion_matrix_percent(observed = observed, predicted = ifelse(predicted > mean(mcp, na.rm = TRUE), 1, 0))
  plot_performance <- ggplot(cp, aes(x = cut_point, y = value, color = variable, linetype = variable)) +
    geom_line(size = 1) +
    geom_vline(xintercept = mcp, size = 1) +
    labs(
      title = paste("Confusion Matrix Performance", title),
      x = "Cut Point",
      y = "Proportion Correct",
      caption = paste0("Observations:", nrow(df_cut_performance), "\nCut point:", round(mcp, 4))
    ) +
    theme(legend.title = element_blank()) +
    scale_color_discrete(name = "") +
    scale_linetype(name = "") +
    theme_bw(base_size = base_size)
  result <- list(
    plot_performance = plot_performance,
    cut_performance = df_cut_performance,
    cut = mcp,
    confusion_matrix = cmatrixp
  )
  return(result)
}
##########################################################################################
# TRAIN TEST DATAFRAME WITH RESPONSES
##########################################################################################
#' @title K-Fold train test sampling
#' @description Splits a dataframe into train and test dataframes for model evaluation. Prepared data include data objects for xgboost.
#' @param df Dataframe containing the dataset to be split.
#' @param model_formula Model formula specifying the predictors and outcome variable.
#' @param k Integer value representing the number of folds. Defaults to 10.
#' @return list with
#' \describe{
#'   \item{f}{the folds: \code{index}, \code{train}, \code{test}, \code{x_test} and \code{y_test}, each a list with one element per fold (\code{f1}, \code{f2}, ...)}
#'   \item{index}{the fold of each row}
#'   \item{model_formula}{the model formula}
#'   \item{variables}{names of the variables in the model formula}
#'   \item{predictors}{names of the predictors}
#'   \item{outcome}{name of the outcome}
#'   \item{xgb}{xgboost data for each fold: \code{train} and \code{test} DMatrix objects, \code{evals}, \code{watchlist}, \code{ytrain} and \code{ytest}}
#' }
#' @importFrom xgboost xgb.DMatrix
#' @importFrom stats get_all_vars
#' @keywords functions
#' @export
#' @details
#' This function performs k-fold cross-validation by splitting the input dataframe into k folds.
#' Each fold serves as a test set once,while the remaining k-1 folds form the training set.
#'
#' The function prepares data objects for xgboost model training and evaluation, including train / test datasets and xgboost DMatrix objects.
#' @examples
#' # Example with the 'infert' dataset
#' infert_formula <- formula(case ~ education + spontaneous + induced)
#' result <- k_fold(infert, k = 10, model_formula = infert_formula)
#'
#' # Example with the 'mtcars' dataset
#' model_formula <- as.formula(
#'   mpg ~ cyl + disp + hp + drat + wt + qsec + vs + am + gear + carb
#' )
#' result <- k_fold(mtcars, k = 2, model_formula = model_formula)
k_fold <- function(df, model_formula, k = 10) {
  variable_names <- names(stats::get_all_vars(model_formula, data = df))
  index <- sample(cut(1:nrow(df), breaks = k, labels = FALSE))
  rows <- 1:nrow(df)
  fold <- xgboost <- list()
  df <- stats::get_all_vars(model_formula, df)
  predictors <- all.vars(model_formula[[3]])
  outcome <- all.vars(model_formula[[2]])
  for (i in 1:k) {
    k_index <- paste0("f", i)
    fold[["index"]][[k_index]] <- iteration_index <- which(index == i)
    fold[["train"]][[k_index]] <- train <- df[rows[-iteration_index], ]
    fold[["test"]][[k_index]] <- test <- df[rows[iteration_index], ]
    fold[["x_test"]][[k_index]] <- test[, predictors]
    fold[["y_test"]][[k_index]] <- test[, outcome]
    xgbtrain <- xgboost::xgb.DMatrix(data = data.matrix(train[, predictors]), label = train[, outcome])
    xgbtest <- xgboost::xgb.DMatrix(data = data.matrix(test[, predictors]), label = test[, outcome])
    evals <- list(train = xgbtrain, test = xgbtest)
    xgboost[[k_index]] <- list(
      train = xgbtrain, test = xgbtest,
      evals = evals,
      watchlist = evals,
      ytrain = fold$train[[k_index]][, outcome],
      ytest = fold$test[[k_index]][, outcome]
    )
    cat(
      "Fold Cases:", i,
      "Train:", nrow(train),
      "Test:", nrow(test),
      "Total:", sum(nrow(train), nrow(test)),
      "Unique Train:", length(unique(row.names(train))),
      "Unique Test:", length(unique(row.names(test))), "\n"
    )
  }
  result <- list(
    f = fold,
    index = index,
    model_formula = model_formula,
    variables = variable_names,
    predictors = predictors,
    outcome = outcome,
    xgb = xgboost
  )
  return(result)
}
##########################################################################################
# TRAIN TEST DATAFRAME WITH RESPONSES
##########################################################################################
#' @title Train test sampling
#' @description Splits a data frame into train, test and validation sets for model evaluation, and prepares the matching xgboost data objects.
#' @param df Dataframe containing the dataset to be split.
#' @param model_formula Model formula specifying the predictors and outcome variable.
#' @param k Integer. Number of folds (random groups of rows); each fold is split into its own train, test and validation sets. Defaults to 1 (one split of the whole data frame).
#' @return list with
#' \describe{
#'   \item{f}{the samples: \code{index} (the row numbers of \code{train}, \code{test} and \code{validation}), \code{train}, \code{test}, \code{validation}, \code{x_test}, \code{y_test}, \code{x_validation} and \code{y_validation}, each a list with one element per fold (\code{fold1}, \code{fold2}, ...)}
#'   \item{index}{the fold of each row}
#'   \item{model_formula}{the model formula}
#'   \item{variables}{names of the variables in the model formula}
#'   \item{predictors}{names of the predictors}
#'   \item{outcome}{name of the outcome}
#'   \item{xgb}{xgboost data for each fold: \code{train}, \code{test} and \code{validation} DMatrix objects, \code{evals}, \code{watchlist}, \code{ytrain}, \code{ytest} and \code{yvalidation}}
#' }
#' @importFrom xgboost xgb.DMatrix
#' @importFrom stats get_all_vars
#' @keywords functions
#' @export
#' @details
#' The rows are randomly assigned to \code{k} folds of (nearly) equal size. Within each fold the rows are shuffled and split into a train set (half of the fold), a test set (a quarter) and a validation set (the remaining quarter). With \code{k = 1} the whole data frame forms one such split.
#' This is not k-fold cross-validation: the folds do not rotate, and each fold's sets come only from that fold's rows.
#'
#' The function prepares data objects for xgboost model training and evaluation, including train, test, and validation datasets and xgboost DMatrix objects.
#' @examples
#' # Example with the 'infert' dataset
#' infert_formula <- formula(case ~ education + spontaneous + induced)
#' result <- k_sample(df = infert, k = 10, model_formula = infert_formula)
#'
#' # Example with the 'mtcars' dataset
#' model_formula <- formula(
#'   mpg ~ cyl + disp + hp + drat + wt + qsec + vs + am + gear + carb
#' )
#' result <- k_sample(df = mtcars, k = 10, model_formula = model_formula)
k_sample <- function(df, model_formula, k = 1) {
  sv <- function(vector) {
    split(vector, ceiling(seq_along(vector) / (length(vector) / 2)))
  }
  variable_names <- names(stats::get_all_vars(model_formula, data = df))
  if (k > 1) {
    index <- sample(cut(1:nrow(df), breaks = k, labels = FALSE))
  } else {
    index <- rep(1, nrow(df))
  }
  rows <- 1:nrow(df)
  fold <- xgb <- list()
  df <- stats::get_all_vars(model_formula, df)
  predictors <- all.vars(model_formula[[3]])
  outcome <- all.vars(model_formula[[2]])
  for (i in 1:k) {
    k_index <- paste0("fold", i)
    iteration_index <- sample(which(index == i))
    train_index <- as.numeric(sv(iteration_index)[[1]])
    test_validation_index <- as.numeric(sv(iteration_index)[[2]])
    test_index <- as.numeric(sv(test_validation_index)[[1]])
    validation_index <- as.numeric(sv(test_validation_index)[[2]])
    fold[["index"]][["train"]][[k_index]] <- rows[train_index]
    fold[["index"]][["test"]][[k_index]] <- rows[test_index]
    fold[["index"]][["validation"]][[k_index]] <- rows[validation_index]
    fold[["train"]][[k_index]] <- train <- df[rows[train_index], ]
    fold[["test"]][[k_index]] <- test <- df[rows[test_index], ]
    fold[["validation"]][[k_index]] <- validation <- df[rows[validation_index], ]
    fold[["x_test"]][[k_index]] <- test[, predictors]
    fold[["y_test"]][[k_index]] <- test[, outcome]
    fold[["x_validation"]][[k_index]] <- validation[, predictors]
    fold[["y_validation"]][[k_index]] <- validation[, outcome]
    xgbtrain <- xgboost::xgb.DMatrix(data = data.matrix(train[, predictors]), label = train[, outcome])
    xgbtest <- xgboost::xgb.DMatrix(data = data.matrix(test[, predictors]), label = test[, outcome])
    xgbvalidation <- xgboost::xgb.DMatrix(data = data.matrix(validation[, predictors]), label = validation[, outcome])
    evals <- list(train = xgbtrain, test = xgbtest)
    xgb[[k_index]] <- list(
      train = xgbtrain,
      test = xgbtest,
      validation = xgbvalidation,
      evals = evals,
      watchlist = evals,
      ytrain = fold$train[[k_index]][, outcome],
      ytest = fold$test[[k_index]][, outcome],
      yvalidation = fold$validation[[k_index]][, outcome]
    )
    cat(
      "Fold Cases:", i,
      "Train:", nrow(train),
      "Test:", nrow(test),
      "Validation:", nrow(validation),
      "Total:", sum(nrow(train), nrow(test), nrow(validation)),
      "Unique Train:", length(unique(row.names(train))),
      "Unique Test:", length(unique(row.names(test))),
      "Unique Validation:", length(unique(row.names(validation))),
      "\n"
    )
  }
  result <- list(
    f = fold,
    index = index,
    model_formula = model_formula,
    variables = variable_names,
    predictors = predictors,
    outcome = outcome,
    xgb = xgb
  )

  return(result)
}
##########################################################################################
# SCALE
##########################################################################################
#' @title Scale and dummy code
#' @description Scales numeric variables between 0 and 1 and creates dummy coding for character and factor variables.
#' @param df Dataframe containing the dataset to be scaled and dummy coded.
#' @param categories Numeric value representing the number of unique values a vector must have to perform dummy coding. Defaults to 10.
#' @return data frame of dummy columns for the character and factor variables, followed by the numeric variables rescaled from 0 to 1
#' @importFrom psych dummy.code
#' @keywords functions
#' @export
#' @details
#' This function processes a dataframe by scaling numeric variables and creating dummy codes for character and factor variables.
#' The numeric variables are scaled between 0 and 1,while the character and factor variables are converted to dummy variables if they have fewer unique values than
#' the specified \code{categories} parameter.
#'
#' The function performs the following steps:
#' \enumerate{
#'   \item Identifies numeric variables in the dataframe and scales them.
#'   \item Identifies character and factor variables and creates dummy variables if they meet the criteria.
#'   \item Combines the scaled numeric variables and dummy variables into a single dataframe.
#' }
#'
#' The output is a dataframe with scaled numeric variables and dummy-coded character / factor variables.
#' @examples
#' # Example with the 'infert' dataset
#' recode_scale_dummy(infert)
#'
#' # Example with a custom dataframe
#' df <- data.frame(
#'   numeric_var = c(1, 2, 3, 4, 5),
#'   factor_var = factor(c("A", "B", "A", "B", "C"))
#' )
#' recode_scale_dummy(df)
recode_scale_dummy <- function(df, categories = 10) {
  index_numeric <- names(df[, sapply(df, is.numeric)])
  if (sum(sapply(df, function(x) is.character(x) | is.factor(x))) > 1) {
    index <- apply(df[, sapply(df, function(x) is.character(x) | is.factor(x))], 2, function(x) length(table(x))) < categories
    index <- names(index)[index]
    dummy <- do.call(data.frame, sapply(df[, index], psych::dummy.code, na.rm = TRUE))
  }
  if (sum(sapply(df, function(x) is.character(x) | is.factor(x))) == 1) {
    index <- sapply(df, function(x) length(unique(x)) < categories && is.character(x) | is.factor(x))
    index <- names(index)[index]
    dummy <- psych::dummy.code(df[, index], na.rm = TRUE)
  }
  if (sum(sapply(df, function(x) is.character(x) | is.factor(x))) == 0) {
    dummy <- NULL
  }
  maxs <- apply(df[, index_numeric], 2, max, na.rm = TRUE)
  mins <- apply(df[, index_numeric], 2, min, na.rm = TRUE)
  scale <- as.data.frame(scale(df[, index_numeric], center = mins, scale = maxs - mins))
  if (!is.null(dummy)) {
    result <- data.frame(dummy, scale)
  } else {
    result <- scale
  }
  row.names(result) <- row.names(df)
  return(result)
}
##########################################################################################
# COMPUTE PROPORTION ACCURATE
##########################################################################################
#' @title Compute accuracy and Cohen's kappa
#' @description Computes the proportion of correct predictions, the proportion at most one class away, and Cohen's kappa with three weightings.
#' @inheritParams confusion
#' @return one-row data frame with
#' \describe{
#'   \item{cm_diagonal}{proportion of correct classifications (diagonal elements)}
#'   \item{cm_off_diagonal}{proportion of observations on the diagonal or next to it, one class away}
#'   \item{kappa_unweighted}{Cohen's kappa with no weights}
#'   \item{kappa_linear}{Cohen's kappa with linear weights}
#'   \item{kappa_squared}{Cohen's kappa with squared weights}
#' }
#' @importFrom irr kappa2
#' @keywords functions
#' @export
#' @details
#' The counts \eqn{n_{ij}} are those of \code{\link{confusion}}: row \eqn{i} is a predicted class and column \eqn{j}
#' an observed class, in the order in which \code{confusion()} sorts them, and \eqn{N} is the number of pairs without
#' a missing value. \code{cm_diagonal} is the share of the pairs on the diagonal,
#' \deqn{\frac{1}{N} \sum_{i=1}^{k} n_{ii}}{(1 / N) sum of n_ii}
#' and \code{cm_off_diagonal} the share on the diagonal or next to it,
#' \deqn{\frac{1}{N} \sum_{|i - j| \le 1} n_{ij}}{(1 / N) sum of n_ij over |i - j| <= 1}
#' Only the classes that occur have a place, so with the classes 1, 2 and 4 the classes 2 and 4 are next to each other.
#' Cohen's kappa compares the weighted agreement \eqn{p_o} with the agreement \eqn{p_e} expected by chance:
#' \deqn{\kappa = \frac{p_o - p_e}{1 - p_e}, \quad p_o = \frac{1}{N} \sum_{i,j} w_{ij} n_{ij}, \quad p_e = \frac{1}{N^2} \sum_{i,j} w_{ij} n_{i+} n_{+j}}{kappa = (p_o - p_e) / (1 - p_e), p_o = (1 / N) sum of w_ij n_ij, p_e = (1 / N^2) sum of w_ij n_i+ n_+j}
#' where \eqn{n_{i+}} and \eqn{n_{+j}} are the row and column totals of the \eqn{k} classes. The weights are
#' \eqn{w_{ij} = 1} when \eqn{i = j} and 0 otherwise for \code{kappa_unweighted}, \eqn{w_{ij} = 1 - |i - j| / (k - 1)}
#' for \code{kappa_linear} and \eqn{w_{ij} = 1 - (i - j)^2 / (k - 1)^2} for \code{kappa_squared}. The kappas come
#' from \code{irr::kappa2()}, which orders the classes as text, so the classes 1, 2 and 10 come in the order 1, 10, 2.
#' @examples
#' # Example with numeric observed and predicted values
#' compute_proportion_accurate(
#'   observed = c(1, 2, 3, 4, 5, 10),
#'   predicted = c(1, 2, 3, 4, 5, 11)
#' )
compute_proportion_accurate <- function(observed, predicted) {
  cmatrix <- confusion(observed = observed, predicted = predicted)
  train_test <- data.frame(observed = observed, predicted = predicted)
  cm_diagonal <- sum(diag(cmatrix)) / sum(matrix(cmatrix, ncol = 1))
  index <- off_diagonal_index(length = nrow(cmatrix))
  data <- c()
  for (i in 1:nrow(cmatrix)) {
    data <- c(data, cmatrix[index[i, 1], index[i, 2]])
    if (index[i, 3] > 0 && index[i, 3] <= nrow(cmatrix)) {
      data <- c(data, cmatrix[index[i, 1], index[i, 3]])
    }
    if (index[i, 4] > 0 && index[i, 4] <= nrow(cmatrix)) {
      data <- c(data, cmatrix[index[i, 1], index[i, 4]])
    }
  }
  cm_off_diagonal <- sum(data) / sum(matrix(cmatrix, ncol = 1))
  kappa_squared <- irr::kappa2(train_test, "squared", sort.levels = TRUE)
  kappa_linear <- irr::kappa2(train_test, "equal", sort.levels = TRUE)
  kappa_unweighted <- irr::kappa2(train_test, "unweighted", sort.levels = TRUE)
  result <- data.frame(
    cm_diagonal = cm_diagonal,
    cm_off_diagonal = cm_off_diagonal,
    kappa_unweighted = kappa_unweighted$value,
    kappa_linear = kappa_linear$value,
    kappa_squared = kappa_squared$value
  )
  return(result)
}
##########################################################################################
# CONFUSION MATRIX
##########################################################################################
#' @title Create a confusion matrix
#' @description Generates a confusion matrix from observed and predicted values.
#' @param observed vector of observed classes, the true class labels
#' @param predicted vector of predicted classes
#' @return table of counts, with the predicted classes in rows and the observed classes in columns
#' @keywords functions
#' @export
#' @details
#' A confusion matrix shows how the predictions of a classification model meet the true classes.
#' Both vectors are turned into text first, so a factor counts by its labels and not by its internal codes.
#' The classes are the labels found in either vector, sorted as numbers when they all are numbers and otherwise
#' as text in which a run of digits counts as a number, so 2 comes before 10. A pair with a missing value is not counted.
#'
#' With the classes \eqn{c_1, \ldots, c_k}, the cell in row \eqn{i} and column \eqn{j} counts the cases predicted
#' as \eqn{c_i} and observed as \eqn{c_j}:
#' \deqn{n_{ij} = \sum_{m=1}^{N} I(\hat{y}_m = c_i) I(y_m = c_j)}{n_ij = sum over the N cases of I(predicted = c_i) I(observed = c_j)}
#' where \eqn{y_m} and \eqn{\hat{y}_m} are the observed and predicted class of case \eqn{m}, and \eqn{I()} is 1
#' when its condition holds and 0 otherwise.
#' @examples
#' # Example with numeric observed and predicted values
#' confusion(observed = c(1, 2, 3, 4, 5, 10), predicted = c(1, 2, 3, 4, 5, 11))
#' # Example with repeated observed and predicted values
#' confusion(observed = c(1, 2, 2, 2, 2), predicted = c(1, 1, 2, 2, 2))
#' # A factor counts by its labels
#' confusion(observed = c(0, 0, 1, 1, 0), predicted = factor(c(0, 1, 1, 1, 0)))
confusion <- function(observed, predicted) {
  observed <- as.character(observed)
  predicted <- as.character(predicted)
  levels <- sort_labels(x = unique(c(observed, predicted)))
  result <- table(
    predicted = factor(predicted, levels = levels),
    observed = factor(observed, levels = levels)
  )
  return(result)
}
##########################################################################################
# CONFUSION MATRIX PERCENT
##########################################################################################
#' @title Confusion matrix with row and column percent
#' @description Generates a confusion matrix from observed and predicted values,including row and column percentages.
#' @inheritParams confusion
#' @return data frame with the counts, the row and column sums, the proportion correct of each row and column (\code{p}) and the overall accuracy, as text with two decimals
#' @keywords functions
#' @note
#' Total measures-Accuracy: (TP+TN)/total\cr
#' Total measures-Prevalence: (TP+FN)/total\cr
#' Total measures-Proportion Incorrectly Classified: (FN+FP)/total\cr
#' Horizontal measures-True Positive Rate-Sensitivity: TP/(TP+FN)\cr
#' Horizontal measures-True Negative Rate-Specificity: TN/(FP+TN)\cr
#' Horizontal measures-False Negative Rate-Miss Rate: FN/(TP+FN)\cr
#' Horizontal measures-False Positive Rate-Fall-out: FP/(FP+TN)\cr
#' Vertical measures-Positive Predictive value-Precision: TP/(TP+FP)\cr
#' Vertical measures-Negative Predictive value: TN/(FN+TN)\cr
#' Vertical measures-False Omission Rate: FN/(FN+TN)\cr
#' Vertical measures-False Discovery Rate: FP/(TP+FP)\cr
#' @export
#' @details
#' This function creates a confusion matrix by comparing the observed (true) class labels with the predicted class labels. Additionally,
#' it calculates row and column percentages to provide a more detailed performance analysis.
#'
#' The function performs the following steps:
#' \enumerate{
#'   \item Computes the confusion matrix from the observed and predicted values.
#'   \item Calculates the overall accuracy by dividing the sum of diagonal elements by the total number of observations.
#'   \item Appends row and column sums to the confusion matrix.
#'   \item Computes precision and recall for each class and appends these metrics to the matrix.
#'   \item Returns a formatted data frame with the confusion matrix,row and column percentages,and overall accuracy.
#' }
#' @examples
#' # Example with numeric observed and predicted values
#' confusion_matrix_percent(
#'   observed = c(1, 2, 3, 4, 5, 10),
#'   predicted = c(1, 2, 3, 4, 5, 11)
#' )
#'
#' # Example with repeated observed and predicted values
#' confusion_matrix_percent(
#'   observed = c(1, 2, 2, 2, 2),
#'   predicted = c(1, 1, 2, 2, 2)
#' )
#'
#' # Example with random observed and predicted values
#' observed <- factor(round(rnorm(10000, m = 10, sd = 1)))
#' predicted <- factor(round(rnorm(10000, m = 10, sd = 1)))
#' confusion_matrix_percent(observed, predicted)
confusion_matrix_percent <- function(observed, predicted) {
  cmatrix <- confusion(observed = observed, predicted = predicted)
  overall_accuracy <- sum(as.numeric(diag(cmatrix))) / sum(as.numeric(matrix(cmatrix, ncol = 1)))
  cmatrix <- cbind(cmatrix, sum = (apply(cmatrix[, 1:ncol(cmatrix)], 1, sum, na.rm = TRUE)))
  cmatrix <- rbind(cmatrix, sum = (apply(cmatrix[1:nrow(cmatrix), ], 2, sum, na.rm = TRUE)))
  dimensions <- dim(cmatrix)
  recall <- precision <- c()
  for (i in 1:dimensions[1]) {
    precision <- c(precision, cmatrix[i, i] / cmatrix[i, ncol(cmatrix)])
    recall <- c(recall, (cmatrix[i, i] / cmatrix[nrow(cmatrix), i]))
  }
  cmatrix <- rbind(cbind(cmatrix, precision), c(recall, overall_accuracy))
  row.names(cmatrix)[nrow(cmatrix)] <- "p"
  colnames(cmatrix)[dim(cmatrix)[[1]]] <- "p"
  cmatrix[is.nan(cmatrix)] <- 0
  result <- data.frame(cmatrix, check.names = FALSE)
  result <- format(round(result, 2), nsmall = 2)
  return(result)
}
##########################################################################################
# PLOT CONFUSION
##########################################################################################
#' @title Plot confusion matrix
#' @description Plots the counts of a confusion matrix as tiles, with the accuracy and Cohen's kappa in the caption.
#' @param observed vector of observed classes, numbers, text or a factor
#' @param predicted vector of predicted classes, as long as \code{observed}
#' @param base_size base font size of the plot
#' @param title text added to the plot title
#' @return ggplot object
#' @importFrom reshape2 melt
#' @importFrom ggplot2 ggplot aes geom_tile geom_text theme_bw theme element_blank scale_fill_continuous scale_x_discrete labs coord_fixed
#' @keywords functions
#' @export
#' @details
#' The tiles hold the counts of \code{\link{confusion}}, with the observed classes along the top and the predicted
#' classes along the side. The caption gives the number of pairs without a missing value and the five measures of
#' \code{\link{compute_proportion_accurate}}, rounded to two decimals: the accuracy, the share of predictions at most
#' one class away from the observed class ("Accuracy with off diagonals"), and Cohen's kappa unweighted, with linear
#' weights and with squared weights.
#' @examples
#' # Example with numeric class labels
#' plot_confusion(
#'   observed = c(1, 2, 3, 1, 2, 3),
#'   predicted = c(1, 2, 3, 1, 2, 3)
#' )
#'
#' # Example with factor class labels
#' observed <- c(rep("male", 10), rep("female", 10), "male", "male")
#' predicted <- c(rep("male", 10), rep("female", 10), "female", "female")
#' plot_confusion(observed = observed, predicted = predicted)
plot_confusion <- function(observed, predicted, base_size = 10, title = "") {
  value <- NULL
  cmatrixp <- confusion_matrix_percent(observed = observed, predicted = predicted)
  cmatrix <- confusion(observed = observed, predicted = predicted)
  pa <- compute_proportion_accurate(observed = observed, predicted = predicted)
  observations <- sum(cmatrix)
  cmatrix <- reshape2::melt(cmatrix)
  cmatrix$observed <- factor(cmatrix$observed, levels = rev(sort(unique(cmatrix$observed))))
  cmatrix$predicted <- factor(cmatrix$predicted, levels = sort(unique(cmatrix$predicted)))
  plot_confusion <- ggplot2::ggplot(cmatrix, ggplot2::aes(x = observed, y = predicted, fill = value)) +
    ggplot2::geom_tile(color = "white") +
    ggplot2::geom_text(ggplot2::aes(x = observed, y = predicted, label = value), color = "black", size = base_size / 2) +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      axis.ticks.x = ggplot2::element_blank(),
      axis.ticks.y = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      panel.background = ggplot2::element_blank(),
      legend.position = "none"
    ) +
    ggplot2::scale_fill_continuous(low = "#fafaff") +
    ggplot2::scale_x_discrete(position = "top") +
    ggplot2::labs(
      title = paste("Confusion Matrix", title),
      caption = paste0(
        "Observations:", observations,
        "\nAccuracy:", round(pa$cm_diagonal, 2),
        "\nAccuracy with off diagonals:", round(pa$cm_off_diagonal, 2),
        "\nKappa unweighted:", round(pa$kappa_unweighted, 2),
        "\nKappa linear:", round(pa$kappa_linear, 2),
        "\nKappa squared:", round(pa$kappa_squared, 2)
      )
    ) +
    ggplot2::coord_fixed()
  return(plot_confusion)
}
##########################################################################################
# EXTENDED CONFUSION MATRIX PLOT (binary)
##########################################################################################
#' @title Plot a confusion matrix with the full set of derived measures
#' @description Draws a 2x2 confusion matrix (raw counts, shaded blue by magnitude)
#' alongside the row, column and overall measures:
#' \describe{
#'   \item{Total measures}{Accuracy, Prevalence, Proportion Incorrectly Classified}
#'   \item{Horizontal measures}{Sensitivity / Miss Rate (observed positive column),
#'     Specificity / Fall-out (observed negative column)}
#'   \item{Vertical measures}{Precision / False Discovery Rate (predicted positive row),
#'     Negative Predictive Value / False Omission Rate (predicted negative row)}
#' }
#'
#' @details
#' With \eqn{TP}, \eqn{TN}, \eqn{FP} and \eqn{FN} the numbers of true positives,
#' true negatives, false positives and false negatives, and
#' \eqn{N = TP + TN + FP + FN} the total number of cases:
#' \describe{
#'   \item{Accuracy}{\eqn{\frac{TP + TN}{N}}{(TP + TN) / N}}
#'   \item{Prevalence}{\eqn{\frac{TP + FN}{N}}{(TP + FN) / N}}
#'   \item{Proportion Incorrectly Classified}{\eqn{\frac{FN + FP}{N} = 1 - \mathrm{Accuracy}}{(FN + FP) / N = 1 - Accuracy}}
#'   \item{Sensitivity (true positive rate, recall)}{\eqn{\frac{TP}{TP + FN}}{TP / (TP + FN)}}
#'   \item{Miss Rate (false negative rate)}{\eqn{\frac{FN}{TP + FN} = 1 - \mathrm{Sensitivity}}{FN / (TP + FN) = 1 - Sensitivity}}
#'   \item{Specificity (true negative rate)}{\eqn{\frac{TN}{FP + TN}}{TN / (FP + TN)}}
#'   \item{Fall-out (false positive rate)}{\eqn{\frac{FP}{FP + TN} = 1 - \mathrm{Specificity}}{FP / (FP + TN) = 1 - Specificity}}
#'   \item{Precision (positive predictive value)}{\eqn{\frac{TP}{TP + FP}}{TP / (TP + FP)}}
#'   \item{False Discovery Rate}{\eqn{\frac{FP}{TP + FP} = 1 - \mathrm{Precision}}{FP / (TP + FP) = 1 - Precision}}
#'   \item{Negative Predictive Value}{\eqn{\frac{TN}{FN + TN}}{TN / (FN + TN)}}
#'   \item{False Omission Rate}{\eqn{\frac{FN}{FN + TN} = 1 - \mathrm{NPV}}{FN / (FN + TN) = 1 - NPV}}
#' }
#'
#' @param observed  Vector of true class labels (2 unique values).
#' @param predicted Vector of predicted class labels (2 unique values, same domain).
#' @param positive  Value treated as the positive class. Defaults to the second
#'   sorted level (matches rwf's \code{confusion()} convention).
#' @param base_size Base font size. Default 10.
#' @param title     Plot title suffix.
#' @return ggplot object
#' @export
#' @importFrom rlang .data
#' @examples
#' plot_confusion_extended(
#'   observed = c(0, 0, 0, 1, 1, 1, 1),
#'   predicted = c(0, 0, 0, 1, 1, 1, 1)
#' )
#' plot_confusion_extended(
#'   observed = c(0, 0, 0, 1, 1, 1, 1),
#'   predicted = c(0, 0, 0, 1, 1, 1, 0),
#'   positive = 0
#' )
#' plot_confusion_extended(
#'   observed = c(0, 0, 0, 1, 1, 1, 1),
#'   predicted = c(0, 0, 0, 1, 1, 1, 0),
#'   positive = 1
#' )
plot_confusion_extended <- function(observed, predicted, positive = NULL, base_size = 10, title = "") {
  observed <- as.character(observed)
  predicted <- as.character(predicted)
  lvls <- sort(unique(c(observed, predicted)))
  if (length(lvls) != 2) stop("plot_confusion_extended() only supports a binary (2-class) confusion matrix")
  if (is.null(positive)) positive <- lvls[2]
  negative <- setdiff(lvls, positive)

  TP <- sum(predicted == positive & observed == positive)
  TN <- sum(predicted == negative & observed == negative)
  FP <- sum(predicted == positive & observed == negative)
  FN <- sum(predicted == negative & observed == positive)
  total <- TP + TN + FP + FN

  accuracy <- (TP + TN) / total
  prevalence <- (TP + FN) / total
  picc <- (FN + FP) / total
  sensitivity <- TP / (TP + FN)
  specificity <- TN / (FP + TN)
  miss_rate <- FN / (TP + FN)
  fallout <- FP / (FP + TN)
  precision <- TP / (TP + FP)
  npv <- TN / (FN + TN)
  for_rate <- FN / (FN + TN)
  fdr <- FP / (TP + FP)

  pct <- function(x) paste0(sprintf("%.1f", x * 100), "%")
  seq_ramp <- grDevices::colorRampPalette(c("#cde2fb", "#0d366b"))(100)
  fill_for <- function(n) seq_ramp[pmax(1, pmin(100, round(n / total * 99) + 1))]

  ink_primary <- "#0b0b0b"
  ink_secondary <- "#52514e"
  margin_fill <- "#f0efec"

  cells <- data.frame(
    col = c(1, 2, 3, 1, 2, 3, 1, 2, 3),
    row = c(3, 3, 3, 2, 2, 2, 1, 1, 1),
    kind = c("main", "main", "margin", "main", "main", "margin", "margin", "margin", "corner"),
    n = c(TP, FP, NA, FN, TN, NA, NA, NA, NA),
    label = c(
      paste0("TP\n", TP, "\n(", pct(TP / total), ")"),
      paste0("FP\n", FP, "\n(", pct(FP / total), ")"),
      paste0("Precision\n", pct(precision), "\nFDR ", pct(fdr)),
      paste0("FN\n", FN, "\n(", pct(FN / total), ")"),
      paste0("TN\n", TN, "\n(", pct(TN / total), ")"),
      paste0("NPV\n", pct(npv), "\nFOR ", pct(for_rate)),
      paste0("Sensitivity\n", pct(sensitivity), "\nMiss Rate ", pct(miss_rate)),
      paste0("Specificity\n", pct(specificity), "\nFall-out ", pct(fallout)),
      paste0("Accuracy ", pct(accuracy), "\nPrevalence ", pct(prevalence), "\nIncorrect ", pct(picc))
    ),
    stringsAsFactors = FALSE
  )
  cells$fill <- ifelse(cells$kind == "main", fill_for(cells$n), margin_fill)
  cells$text_color <- ifelse(cells$kind == "main" & !is.na(cells$n) & cells$n / total > 0.5, "#ffffff", ink_primary)

  col_label_vec <- c(paste0("Observed: ", positive), paste0("Observed: ", negative), "")
  row_label_vec <- c("", paste0("Predicted: ", negative), paste0("Predicted: ", positive))

  ggplot2::ggplot(cells, ggplot2::aes(x = .data$col, y = .data$row)) +
    ggplot2::geom_tile(ggplot2::aes(fill = .data$fill), color = "#fcfcfb", linewidth = 2, width = 0.96, height = 0.96) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label, color = .data$text_color), size = base_size / 3, lineheight = 0.95, fontface = "bold") +
    ggplot2::scale_fill_identity() +
    ggplot2::scale_color_identity() +
    ggplot2::scale_x_continuous(breaks = 1:3, labels = col_label_vec, position = "top", expand = c(0.02, 0.02)) +
    ggplot2::scale_y_continuous(breaks = 1:3, labels = row_label_vec, expand = c(0.02, 0.02)) +
    ggplot2::coord_fixed() +
    ggplot2::labs(
      title = paste("Confusion Matrix", title), x = NULL, y = NULL,
      caption = paste0("Observations: ", total)
    ) +
    ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      axis.text    = ggplot2::element_text(color = ink_secondary, face = "bold"),
      axis.ticks   = ggplot2::element_blank(),
      panel.grid   = ggplot2::element_blank(),
      plot.title   = ggplot2::element_text(color = ink_primary, face = "bold"),
      plot.caption = ggplot2::element_text(color = ink_secondary)
    )
}
