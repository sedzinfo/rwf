##########################################################################################
# Shared fixtures: small xgboost models on infert and mtcars, single-threaded
##########################################################################################
skip_if_no_xgboost <- function() {
  skip_on_cran()
  skip_if_not_installed("xgboost")
}

xgb_formula <- case ~ spontaneous + induced + age

fit_classification <- function() {
  withr::local_seed(1)
  split <- quietly(k_fold(df = infert, model_formula = xgb_formula, k = 2))
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", nthread = 1, max_depth = 2, eta = 0.3),
    data = split$xgb$f1$train, nrounds = 5, evals = split$xgb$f1$evals, verbose = 0
  )
  list(split = split, model = model)
}

fit_regression <- function() {
  withr::local_seed(2)
  split <- quietly(k_fold(df = mtcars, model_formula = mpg ~ cyl + wt + hp, k = 2))
  model <- xgboost::xgb.train(
    params = list(objective = "reg:squarederror", nthread = 1, max_depth = 2, eta = 0.3),
    data = split$xgb$f1$train, nrounds = 5, evals = split$xgb$f1$evals, verbose = 0
  )
  list(split = split, model = model)
}

fit_early_stopping <- function() {
  withr::local_seed(1)
  split <- quietly(k_fold(df = infert, model_formula = xgb_formula, k = 2))
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", nthread = 1, max_depth = 2, eta = 0.3),
    data = split$xgb$f1$train, nrounds = 8, evals = split$xgb$f1$evals, verbose = 0,
    early_stopping_rounds = 3
  )
  list(split = split, model = model)
}

# a model trained on a matrix without column names: it does not know its feature names
fit_unnamed <- function() {
  withr::local_seed(1)
  split <- quietly(k_fold(df = infert, model_formula = xgb_formula, k = 2))
  train <- split$f$train$f1[, c("spontaneous", "induced", "age")]
  x <- data.matrix(train)
  colnames(x) <- NULL
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", nthread = 1, max_depth = 2),
    data = xgboost::xgb.DMatrix(data = x, label = split$f$train$f1$case), nrounds = 3, verbose = 0
  )
  list(split = split, model = model, train = train)
}

# a model whose trees are single leaves (no splits), without feature names
fit_stump <- function() {
  withr::local_seed(1)
  split <- quietly(k_fold(df = infert, model_formula = xgb_formula, k = 2))
  x <- data.matrix(split$f$train$f1[, c("spontaneous", "induced", "age")])
  colnames(x) <- NULL
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", nthread = 1, max_depth = 2, min_child_weight = 1e6),
    data = xgboost::xgb.DMatrix(data = x, label = rep(1, nrow(x))), nrounds = 2, verbose = 0
  )
  list(split = split, model = model)
}

# hand-written log loss, AUC (Mann-Whitney) and a null-safe label reader
hand_logloss <- function(y, p) -mean(y * log(p) + (1 - y) * log(1 - p))
hand_auc <- function(y, p) {
  n1 <- sum(y == 1)
  n0 <- sum(y == 0)
  (sum(rank(p)[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
plot_title <- function(p) ggplot2::get_labs(p)$title

##########################################################################################
# report_xgboost
##########################################################################################
test_that("report_xgboost predictions match predict() on the held-out fold", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  test <- fit$split$f$test$f1
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "case", file = NULL))
  expect_named(rwf, c("plots", "result", "observed", "predicted", "feature_names"))
  expect_setequal(rwf$feature_names, all.vars(xgb_formula[[3]]))
  expect_equal(rwf$observed, test$case)
  expect_equal(rwf$predicted, predict(fit$model, fit$split$xgb$f1$test))
  expect_true(all(rwf$predicted > 0 & rwf$predicted < 1))
  expect_true(all(c("regression", "performance", "depth", "cover", "weight", "importance") %in% names(rwf$plots)))
  expect_equal(
    rwf$plots$performance$cut_performance,
    suppressWarnings(result_confusion_performance(observed = test$case, predicted = rwf$predicted)$cut_performance)
  )
})

test_that("report_xgboost importance and depth plots carry xgboost's own tables", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  expect_null(rwf$observed)
  expect_null(rwf$predicted)
  expect_null(rwf$plots$regression)
  importance <- as.data.frame(xgboost::xgb.importance(model = fit$model))
  plotted <- rwf$plots$importance$data
  for (metric in c("Gain", "Cover", "Frequency")) {
    values <- plotted$value[plotted$Metric == metric]
    names(values) <- as.character(plotted$Factor[plotted$Metric == metric])
    expect_equal(unname(values[importance$Feature]), importance[[metric]])
  }
  depth <- data.frame(xgboost::xgb.plot.deepness(fit$model, which = "max.depth", plot = FALSE))
  expect_equal(rwf$plots$depth$data, depth)
  expect_equal(rwf$result$model_call$Parameters, "Call")
})

test_that("report_xgboost validates its inputs", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  test <- fit$split$f$test$f1
  expect_error(report_xgboost(model = lm(mpg ~ wt, data = mtcars)), "xgboost booster")
  expect_error(report_xgboost(model = fit$model, validation_data = test, file = NULL), "label must be provided")
  expect_error(report_xgboost(model = fit$model, validation_data = test, label = "outcome", file = NULL), "label must be provided")
  expect_error(
    report_xgboost(model = fit$model, validation_data = test[, c("case", "age")], label = "case", file = NULL),
    "missing required features"
  )
})

test_that("report_xgboost writes the pdf and Excel reports", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  dir <- withr::local_tempdir()
  file <- file.path(dir, "classification")
  quietly(report_xgboost(model = fit$model, validation_data = fit$split$f$test$f1, label = "case", file = file))
  expect_true(file.exists(paste0(file, ".xlsx")))
  expect_true(length(list.files(dir, pattern = "\\.pdf$")) > 0)
  sheets <- openxlsx::getSheetNames(paste0(file, ".xlsx"))
  expect_true(all(c("Confusion Matrix", "Feature Importance") %in% sheets))
  importance <- openxlsx::read.xlsx(paste0(file, ".xlsx"), sheet = "Feature Importance", startRow = 1)
  expect_true(any(vapply(importance, function(column) setequal(stats::na.omit(column), all.vars(xgb_formula[[3]])), logical(1))))
})

test_that("report_xgboost reports the hyperparameters and the evaluation log", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  expect_true("objective" %in% rwf$result$parameters$Hyperparameter)
  expect_equal(rwf$result$parameters$value[rwf$result$parameters$Hyperparameter == "objective"], "binary:logistic")
  expect_equal(rwf$result$evaluation_log, data.frame(attributes(fit$model)$evaluation_log))
  expect_equal(nrow(rwf$result$evaluation_log), 5)
})

test_that("report_xgboost does not run classification diagnostics for a regression model", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_regression()
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = fit$split$f$test$f1, label = "mpg", file = NULL))
  expect_null(rwf$plots$performance)
  expect_false(is.null(rwf$plots$regression))
})

test_that("report_xgboost regression reports the observed outcome and the features", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_regression()
  test <- fit$split$f$test$f1
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "mpg", file = NULL))
  expect_equal(rwf$observed, test$mpg)
  expect_length(rwf$predicted, nrow(test))
  expect_setequal(rwf$feature_names, c("cyl", "wt", "hp"))
})

test_that("report_xgboost predicts with the columns in the model's feature order", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_regression()
  test <- fit$split$f$test$f1
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "mpg", file = NULL))
  expect_equal(rwf$feature_names, c("cyl", "wt", "hp"))
  expect_equal(rwf$predicted, predict(fit$model, fit$split$xgb$f1$test))
})

test_that("report_xgboost validation metrics for classification match a hand calculation", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  test <- fit$split$f$test$f1
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "case", file = NULL))
  metrics <- rwf$result$validation_metrics
  value <- function(name) metrics$value[metrics$Metric == name]
  p <- rwf$predicted
  expect_equal(metrics$Metric, c("N", "AUC", "Log loss", "Accuracy (cut-off 0.5)"))
  expect_equal(value("N"), nrow(test))
  expect_equal(value("AUC"), hand_auc(test$case, p), tolerance = 1e-8)
  expect_equal(value("Log loss"), hand_logloss(test$case, p), tolerance = 1e-8)
  expect_equal(value("Accuracy (cut-off 0.5)"), mean((p >= 0.5) == test$case))
})

test_that("report_xgboost validation metrics for regression match a hand calculation", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_regression()
  test <- fit$split$f$test$f1
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "mpg", file = NULL))
  metrics <- rwf$result$validation_metrics
  value <- function(name) metrics$value[metrics$Metric == name]
  error <- rwf$predicted - test$mpg
  expect_equal(metrics$Metric, c("N", "RMSE", "MAE", "Mean error", "R squared"))
  expect_equal(value("N"), nrow(test))
  expect_equal(value("RMSE"), sqrt(sum(error^2) / length(error)))
  expect_equal(value("MAE"), sum(abs(error)) / length(error))
  expect_equal(value("Mean error"), sum(error) / length(error))
  expect_equal(value("R squared"), summary(stats::lm(test$mpg ~ rwf$predicted))$r.squared)
  expect_null(rwf$plots$performance)
})

test_that("report_xgboost reads the hyperparameters and the call from the model", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  parameters <- rwf$result$parameters
  value <- function(name) parameters$value[parameters$Hyperparameter == name]
  expect_named(parameters, c("Hyperparameter", "value"))
  expect_equal(value("objective"), "binary:logistic")
  expect_equal(value("max_depth"), "2")
  expect_equal(value("eta"), "0.3")
  expect_equal(value("nthread"), "1")
  expect_match(rwf$result$model_call$value, "xgboost::xgb.train(params=list(", fixed = TRUE)
})

test_that("report_xgboost evaluation log is the training log of the model", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  log <- rwf$result$evaluation_log
  expect_equal(log, data.frame(attributes(fit$model)$evaluation_log))
  expect_equal(log$iter, 1:5)
  expect_named(log, c("iter", "train_logloss", "test_logloss"))
  # the log loss on the held-out fold, from the predictions of the first k trees
  test <- fit$split$xgb$f1$test
  y <- fit$split$f$test$f1$case
  by_hand <- vapply(1:5, function(k) hand_logloss(y, predict(fit$model, test, iterationrange = c(1, k))), numeric(1))
  expect_equal(log$test_logloss, by_hand, tolerance = 1e-5)
  error_plot <- rwf$plots$error
  expect_equal(nrow(error_plot$data), 10)
  expect_equal(sort(unique(error_plot$data$Iteration)), 1:5)
  expect_equal(
    sort(error_plot$data$value[error_plot$data$Iteration == 2]),
    sort(c(log$train_logloss[2], log$test_logloss[2]))
  )
})

test_that("report_xgboost model summary shows the best iteration and score after early stopping", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_early_stopping()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  summary <- rwf$result$model_summary
  value <- function(name) summary$value[summary$Statistic == name]
  test <- fit$split$xgb$f1$test
  y <- fit$split$f$test$f1$case
  rounds <- xgboost::xgb.get.num.boosted.rounds(fit$model)
  by_hand <- vapply(seq_len(rounds), function(k) hand_logloss(y, predict(fit$model, test, iterationrange = c(1, k))), numeric(1))
  expect_lt(rounds, 8)
  expect_equal(value("Objective"), "binary:logistic")
  expect_equal(value("Boosting rounds"), as.character(rounds))
  expect_equal(value("Features"), "3")
  expect_equal(value("Best iteration"), as.character(which.min(by_hand)))
  expect_equal(value("Best score"), paste0("test-logloss: ", signif(min(by_hand), 4)))
})

test_that("report_xgboost model summary has no best iteration without early stopping", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  summary <- rwf$result$model_summary
  expect_equal(summary$Statistic, c("Objective", "Boosting rounds", "Features", "Best iteration", "Best score"))
  expect_equal(summary$value[summary$Statistic == "Boosting rounds"], "5")
  expect_true(all(is.na(summary$value[summary$Statistic %in% c("Best iteration", "Best score")])))
})

test_that("report_xgboost base_size sets the theme size of every plot and the error line width", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL, base_size = 16))
  default <- quietly(report_xgboost(model = fit$model, file = NULL))
  for (name in c("depth", "cover", "weight", "error", "importance")) {
    expect_equal(rwf$plots[[name]]$theme$text$size, 16, info = name)
    expect_equal(default$plots[[name]]$theme$text$size, 10, info = name)
  }
  expect_equal(rwf$plots$error$layers[[1]]$aes_params$linewidth, 16 / 15)
  expect_equal(default$plots$error$layers[[1]]$aes_params$linewidth, 10 / 15)
})

test_that("report_xgboost title is added to the error and importance plot titles", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL, title = "Infert"))
  expect_equal(plot_title(rwf$plots$error), "Training Log: Infert")
  expect_equal(plot_title(rwf$plots$importance), "Importance Infert")
  plain <- quietly(report_xgboost(model = fit$model, file = NULL))
  expect_equal(plot_title(plain$plots$error), "Training Log: ")
})

test_that("report_xgboost title names the pdf and w and h set its page size", {
  skip_if_no_xgboost()
  skip_if_not_installed("pdftools")
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  dir <- withr::local_tempdir()
  file <- file.path(dir, "sized")
  quietly(report_xgboost(model = fit$model, file = file, title = "Mine", w = 6, h = 4))
  pdf_file <- paste0(file, "_Mine.pdf")
  expect_true(file.exists(pdf_file))
  size <- pdftools::pdf_pagesize(pdf_file)
  # 72 points per inch
  expect_true(all(size$width == 6 * 72 & size$height == 4 * 72))
})

test_that("report_xgboost fast leaves the evaluation log out of the workbook", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  dir <- withr::local_tempdir()
  slow <- file.path(dir, "slow")
  fast <- file.path(dir, "fast")
  quietly(report_xgboost(model = fit$model, file = slow, fast = FALSE))
  quietly(report_xgboost(model = fit$model, file = fast, fast = TRUE))
  expect_true("Evaluation Log" %in% openxlsx::getSheetNames(paste0(slow, ".xlsx")))
  expect_false("Evaluation Log" %in% openxlsx::getSheetNames(paste0(fast, ".xlsx")))
  expect_true("Feature Importance" %in% openxlsx::getSheetNames(paste0(fast, ".xlsx")))
  log <- openxlsx::read.xlsx(paste0(slow, ".xlsx"), sheet = "Evaluation Log")
  expect_equal(log$test_logloss, attributes(fit$model)$evaluation_log$test_logloss, tolerance = 1e-6)
})

test_that("report_xgboost replaces an existing workbook", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  dir <- withr::local_tempdir()
  file <- file.path(dir, "again")
  writeLines("not a workbook", paste0(file, ".xlsx"))
  quietly(report_xgboost(model = fit$model, file = file))
  # saveWorkbook(overwrite = TRUE) would replace the file anyway: this pins the outcome, not the file.remove
  sheets <- openxlsx::getSheetNames(paste0(file, ".xlsx"))
  expect_true(all(c("Model Summary", "Feature Importance", "Hyperparameters", "Evaluation Log") %in% sheets))
})

test_that("report_xgboost falls back to the booster parameters when the config has no objective", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_regression()
  test <- fit$split$f$test$f1
  local_mocked_bindings(xgb.config = function(...) stop("no config"), .package = "xgboost")
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "mpg", file = NULL))
  expect_equal(rwf$result$model_summary$value[1], "reg:squarederror")
  expect_null(rwf$plots$performance)
  expect_true("RMSE" %in% rwf$result$validation_metrics$Metric)
})

test_that("report_xgboost names the importance column Feature when xgboost calls it otherwise", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  real <- xgboost::xgb.importance
  local_mocked_bindings(xgb.importance = function(...) {
    table <- as.data.frame(real(...))
    names(table)[1] <- "Variable"
    table
  }, .package = "xgboost")
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  expect_equal(names(rwf$result$importance)[1], "Variable")
  expect_setequal(as.character(rwf$plots$importance$data$Factor), all.vars(xgb_formula[[3]]))
  gain <- rwf$plots$importance$data
  expect_equal(
    sort(gain$value[gain$Metric == "Gain"]),
    sort(as.data.frame(real(model = fit$model))$Gain)
  )
})

test_that("report_xgboost works on a model reloaded from disk, which has no hyperparameters or log", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  path <- withr::local_tempfile(fileext = ".ubj")
  xgboost::xgb.save(fit$model, path)
  reloaded <- xgboost::xgb.load(path)
  test <- fit$split$f$test$f1
  dir <- withr::local_tempdir()
  file <- file.path(dir, "reloaded")
  rwf <- quietly(report_xgboost(model = reloaded, validation_data = test, label = "case", file = file))
  expect_equal(nrow(rwf$result$parameters), 0)
  expect_named(rwf$result$parameters, c("Hyperparameter", "value"))
  expect_equal(nrow(rwf$result$evaluation_log), 0)
  expect_null(rwf$plots$error)
  expect_equal(rwf$predicted, predict(fit$model, fit$split$xgb$f1$test), tolerance = 1e-6)
  sheets <- openxlsx::getSheetNames(paste0(file, ".xlsx"))
  expect_false(any(c("Hyperparameters", "Evaluation Log") %in% sheets))
  expect_true("Model Summary" %in% sheets)
})

test_that("report_xgboost names the features of a model without feature names as xgboost does", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_unnamed()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  expect_equal(rwf$feature_names, c("f0", "f1", "f2"))
  expect_equal(rwf$result$model_summary$value[rwf$result$model_summary$Statistic == "Features"], "3")
  expect_equal(rwf$result$importance, as.data.frame(xgboost::xgb.importance(model = fit$model)))
})

test_that("report_xgboost gives each feature of a model without feature names its own importance", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  withr::local_seed(1)
  x <- matrix(stats::rnorm(1200), ncol = 3)
  # the third column decides the outcome, so the trees split on it first: the tree dump
  # lists the features in the order 2, 0, 1, which is not the order of the columns
  y <- as.numeric(x[, 3] + 0.3 * x[, 1] + stats::rnorm(400, sd = 0.3) > 0)
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", nthread = 1, max_depth = 2),
    data = xgboost::xgb.DMatrix(data = x, label = y), nrounds = 5, verbose = 0
  )
  rwf <- quietly(report_xgboost(model = model, file = NULL))
  importance <- rwf$result$importance
  expect_equal(importance$Feature[which.max(importance$Gain)], "f2")
  expect_equal(importance, as.data.frame(xgboost::xgb.importance(model = model)))
  # a model that splits on one column still has three features
  one_split <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", nthread = 1, max_depth = 1),
    data = xgboost::xgb.DMatrix(data = x, label = y), nrounds = 1, verbose = 0
  )
  rwf <- quietly(report_xgboost(model = one_split, file = NULL))
  expect_equal(rwf$result$importance$Feature, "f2")
  expect_equal(rwf$result$model_summary$value[rwf$result$model_summary$Statistic == "Features"], "3")
})

test_that("report_xgboost scores validation data for a model trained on an unnamed matrix", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_unnamed()
  test <- fit$split$f$test$f1
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "case", file = NULL))
  x <- data.matrix(test[, c("spontaneous", "induced", "age")])
  colnames(x) <- NULL
  expect_equal(rwf$predicted, predict(fit$model, xgboost::xgb.DMatrix(data = x)))
  expect_equal(rwf$feature_names, c("spontaneous", "induced", "age"))
  expect_equal(
    rwf$result$importance,
    as.data.frame(xgboost::xgb.importance(model = fit$model, feature_names = c("spontaneous", "induced", "age")))
  )
})

test_that("report_xgboost stops when validation_data has more columns than a model without feature names has features", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_unnamed()
  test <- cbind(fit$split$f$test$f1, extra = 1)
  expect_error(
    suppressWarnings(report_xgboost(model = fit$model, validation_data = test, label = "case", file = NULL)),
    "the model has no feature names and 3 features, but validation_data has 4 columns besides label"
  )
})

test_that("report_xgboost takes the predictors from validation_data when the model has no splits", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_stump()
  test <- fit$split$f$test$f1[, c("case", "spontaneous", "induced", "age")]
  rwf <- quietly(report_xgboost(model = fit$model, validation_data = test, label = "case", file = NULL))
  # every other column is a predictor, in the order of the data
  expect_equal(rwf$feature_names, c("spontaneous", "induced", "age"))
  # a tree of one leaf predicts the same probability for every row
  expect_length(unique(round(rwf$predicted, 10)), 1)
  expect_equal(length(rwf$predicted), nrow(test))
})

test_that("report_xgboost with a model without splits and no validation data counts the model's features", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_stump()
  rwf <- quietly(report_xgboost(model = fit$model, file = NULL))
  expect_equal(rwf$feature_names, c("f0", "f1", "f2"))
  expect_equal(rwf$result$model_summary$value[rwf$result$model_summary$Statistic == "Features"], "3")
  expect_equal(nrow(rwf$result$importance), 0)
})

test_that("report_xgboost without a label for a model without splits asks for the label", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_stump()
  test <- fit$split$f$test$f1[, c("case", "spontaneous", "induced", "age")]
  expect_error(suppressWarnings(report_xgboost(model = fit$model, validation_data = test, file = NULL)), "label must be provided")
})

test_that("report_xgboost cannot infer predictors from validation_data that holds only the label", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_stump()
  only_label <- fit$split$f$test$f1[, "case", drop = FALSE]
  expect_error(
    suppressWarnings(report_xgboost(model = fit$model, validation_data = only_label, label = "case", file = NULL)),
    "Could not infer predictor columns"
  )
})

##########################################################################################
# plot_trees_xgboost
##########################################################################################
test_that("plot_trees_xgboost saves the multi-tree widget as <file>.html in the working directory", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  skip_if_not_installed("DiagrammeR")
  fit <- fit_classification()
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  saved <- new.env()
  local_mocked_bindings(saveWidget = function(widget, file, selfcontained = TRUE, ...) {
    saved$widget <- widget
    saved$file <- file
    saved$selfcontained <- selfcontained
    invisible(NULL)
  }, .package = "htmlwidgets")
  suppressWarnings(plot_trees_xgboost(model = fit$model, train = fit$split$f$train$f1, file = "trees"))
  expect_s3_class(saved$widget, "htmlwidget")
  expect_equal(normalizePath(saved$file, mustWork = FALSE), normalizePath(file.path(dir, "trees.html"), mustWork = FALSE))
  expect_true(saved$selfcontained)
})

test_that("plot_trees_xgboost writes a self-contained html file", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  skip_if_not_installed("DiagrammeR")
  skip_if_not(
    requireNamespace("rmarkdown", quietly = TRUE) && rmarkdown::pandoc_available(),
    "pandoc is needed to save a self-contained widget"
  )
  fit <- fit_classification()
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  suppressWarnings(plot_trees_xgboost(model = fit$model, train = fit$split$f$train$f1, file = "trees"))
  expect_true(file.exists(file.path(dir, "trees.html")))
})

test_that("plot_trees_xgboost uses only arguments that xgboost still accepts", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  skip_if_not_installed("DiagrammeR")
  fit <- fit_classification()
  withr::local_dir(withr::local_tempdir())
  local_mocked_bindings(saveWidget = function(...) invisible(NULL), .package = "htmlwidgets")
  expect_no_warning(plot_trees_xgboost(model = fit$model, train = fit$split$f$train$f1, file = "trees"))
})

test_that("plot_trees_xgboost labels the trees of a model without feature names with the columns of train", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  skip_if_not_installed("DiagrammeR")
  fit <- fit_unnamed()
  withr::local_dir(withr::local_tempdir())
  saved <- new.env()
  local_mocked_bindings(saveWidget = function(widget, file, ...) {
    saved$diagram <- widget$x$diagram
    invisible(NULL)
  }, .package = "htmlwidgets")
  suppressWarnings(plot_trees_xgboost(model = fit$model, train = fit$train, file = "trees"))
  expect_true(any(vapply(names(fit$train), grepl, logical(1), x = saved$diagram, fixed = TRUE)))
  # the model itself is not renamed: the labels go on a copy
  expect_length(xgboost::getinfo(fit$model, "feature_name"), 0)
})

test_that("plot_trees_xgboost leaves the labels alone when train has another number of columns", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  skip_if_not_installed("DiagrammeR")
  fit <- fit_unnamed()
  withr::local_dir(withr::local_tempdir())
  saved <- new.env()
  local_mocked_bindings(saveWidget = function(widget, file, ...) {
    saved$diagram <- widget$x$diagram
    invisible(NULL)
  }, .package = "htmlwidgets")
  suppressWarnings(plot_trees_xgboost(model = fit$model, train = fit$train[, 1:2], file = "trees"))
  expect_false(any(vapply(names(fit$train), grepl, logical(1), x = saved$diagram, fixed = TRUE)))
})

test_that("plot_trees_xgboost passes the feature names and tree options to xgboost versions that take them", {
  skip_if_no_xgboost()
  withr::local_pdf(file.path(withr::local_tempdir(), "plots.pdf"))
  fit <- fit_classification()
  withr::local_dir(withr::local_tempdir())
  called <- new.env()
  # the signature of xgboost < 3
  local_mocked_bindings(xgb.plot.multi.trees = function(model, feature_names = NULL, features_keep = 5, fill = FALSE, use.names = TRUE, ...) {
    called$args <- list(feature_names = feature_names, features_keep = features_keep, fill = fill, use.names = use.names)
    "widget"
  }, .package = "xgboost")
  local_mocked_bindings(saveWidget = function(widget, file, selfcontained = TRUE, ...) {
    called$widget <- widget
    called$file <- file
    invisible(NULL)
  }, .package = "htmlwidgets")
  plot_trees_xgboost(model = fit$model, train = fit$split$f$train$f1, file = "old")
  expect_equal(called$args$feature_names, colnames(fit$split$f$train$f1))
  expect_equal(called$args$features_keep, 10)
  expect_true(called$args$fill)
  expect_false(called$args$use.names)
  expect_equal(called$widget, "widget")
  expect_match(called$file, "/old.html$")
})
