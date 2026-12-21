##########################################################################################
# helpers
##########################################################################################
# Two dimensions of the OCEAN data, E and N, with 4 items each (0 is the missing-data code)
ocean_dimensions <- function() {
  items <- c(paste0("E", 1:4), paste0("N", 1:4))
  df <- df_ocean[1:1000, items]
  df[df == 0] <- NA
  list(df = df, dimensions = data.frame(
    dimension = substr(items, 1, 1), subquestion_text = items,
    key = ifelse(items %in% c("E2", "E4", "N2", "N4"), 1, -1)
  ))
}

# Runs compute_efa_cfa without printing its messages, and returns its result and messages
run_efa_cfa <- function(data, file) {
  messages <- character()
  result <- withCallingHandlers(
    compute_efa_cfa(dimensions = data$dimensions, df_response = data$df, filename = file),
    message = function(m) {
      messages <<- c(messages, conditionMessage(m))
      invokeRestart("muffleMessage")
    }
  )
  list(result = result, messages = messages)
}

model_4_columns <- c("unstandardized", "standardized", "index_cfa", "fit_CFA")
model_5_columns <- c("unstandardized_RI", "RI_u", "standardized_RI", "RI_s", "fit_CFA_RI")

# Five simulated items of one dimension Q (one factor; Q3, Q4 and Q5 share extra variance), on a 1-5 scale
# key: Q1, Q2 and Q4 are scored as they are (-1), Q3 and Q5 are reverse scored (1)
simulated_dimension <- function() {
  df <- withr::with_seed(1, {
    n <- 300
    f <- rnorm(n)
    z <- rnorm(n)
    item <- function(loading, extra = 0) pmin(5, pmax(1, round(3 + loading * f + extra * z + rnorm(n, sd = 0.8))))
    data.frame(Q1 = item(1), Q2 = item(0.8), Q3 = item(0.9, 0.9), Q4 = item(0.7, 0.9), Q5 = item(0.6, 0.9))
  })
  list(df = df, dimensions = data.frame(dimension = "Q", subquestion_text = names(df), key = c(-1, -1, 1, -1, 1)))
}

# Like run_efa_cfa, but also returns the warnings and passes the other arguments on to compute_efa_cfa
collect_efa_cfa <- function(dimensions, df_response, filename, ...) {
  messages <- warnings <- character()
  utils::capture.output(
    result <- withCallingHandlers(
      compute_efa_cfa(dimensions = dimensions, df_response = df_response, filename = filename, ...),
      message = function(m) {
        messages <<- c(messages, conditionMessage(m))
        invokeRestart("muffleMessage")
      },
      warning = function(w) {
        warnings <<- c(warnings, conditionMessage(w))
        invokeRestart("muffleWarning")
      }
    )
  )
  list(result = result, messages = messages, warnings = warnings)
}

# The runs of the simulated dimension and of the two OCEAN dimensions are slow, so the tests share them (read only)
efa_cfa_runs <- new.env()
shared_run <- function(name) {
  if (is.null(efa_cfa_runs[[name]])) {
    directory <- withr::local_tempdir(.local_envir = testthat::teardown_env())
    data <- if (name == "simulated") simulated_dimension() else ocean_dimensions()
    file <- file.path(directory, "efa_cfa.xlsx")
    efa_cfa_runs[[name]] <- c(collect_efa_cfa(data$dimensions, data$df, file), list(data = data, file = file))
  }
  efa_cfa_runs[[name]]
}

##########################################################################################
# compute_efa_cfa
##########################################################################################
test_that("compute_efa_cfa keeps Model 4 of a dimension whose Model 5 does not converge", {
  data <- ocean_dimensions()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  reference <- run_efa_cfa(data, file)$result
  e <- reference$efa_cfa_models$dimension == "E"
  expect_false(anyNA(reference$efa_cfa_models[e & !is.na(reference$efa_cfa_models$variable), "standardized_RI"]))

  # one iteration is not enough for Model 5 (the model with the random intercept factor RI) of E to converge
  cfa <- lavaan::cfa
  local_mocked_bindings(cfa = function(model, ...) {
    if (startsWith(model, "E=~") && grepl("RI=~", model, fixed = TRUE)) {
      return(cfa(model, ..., control = list(iter.max = 1)))
    }
    cfa(model, ...)
  }, .package = "lavaan")
  run <- run_efa_cfa(data, file)
  result <- run$result

  expect_true(any(grepl("Model 5 (random intercept) of E is left out: it did not converge", run$messages, fixed = TRUE)))
  # Model 4 of E is kept as it is when Model 5 converges; only the Model 5 columns of E are NA
  expect_equal(result$efa_cfa_models[e, model_4_columns], reference$efa_cfa_models[e, model_4_columns])
  expect_true(all(is.na(result$efa_cfa_models[e, model_5_columns])))
  expect_equal(result$efa_cfa_models[!e, ], reference$efa_cfa_models[!e, ])
  expect_equal(result$cfa_scores, reference$cfa_scores)
  expect_equal(result$cfa_coefficients, reference$cfa_coefficients)
  expect_identical(unique(openxlsx::read.xlsx(file, sheet = "CFA_RI_Coefficients")$dimension), "N")
})

test_that("compute_efa_cfa leaves out the whole CFA of a dimension whose Model 4 fails", {
  data <- ocean_dimensions()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  reference <- run_efa_cfa(data, file)$result

  cfa <- lavaan::cfa
  local_mocked_bindings(cfa = function(model, ...) {
    if (startsWith(model, "E=~") && !grepl("RI=~", model, fixed = TRUE)) {
      stop("Model 4 failed")
    }
    cfa(model, ...)
  }, .package = "lavaan")
  run <- run_efa_cfa(data, file)
  result <- run$result

  expect_true(any(grepl("Skipping the CFA of E due to an error: Model 4 failed", run$messages, fixed = TRUE)))
  e <- result$efa_cfa_models$dimension == "E"
  expect_true(all(is.na(result$efa_cfa_models[e, c(model_4_columns, model_5_columns)])))
  expect_identical(names(result$cfa_scores), "N")
  expect_equal(result$efa_cfa_models[!e, ], reference$efa_cfa_models[!e, ])
})

test_that("compute_efa_cfa stops on a dimensions table or responses it cannot use", {
  data <- ocean_dimensions()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  run <- function(dimensions = data$dimensions, df_response = data$df) {
    quietly(compute_efa_cfa(dimensions = dimensions, df_response = df_response, filename = file))
  }

  expect_error(run(dimensions = data$dimensions[, c("dimension", "key")]), "dimensions is missing the column(s): subquestion_text", fixed = TRUE)
  expect_error(run(dimensions = data$dimensions[, "dimension", drop = FALSE]), "subquestion_text, key", fixed = TRUE)
  # key must be 1 or -1, as a number
  bad_key <- data$dimensions
  bad_key$key[2] <- 0
  expect_error(run(dimensions = bad_key), "dimensions$key must be 1 (reverse scored item) or -1", fixed = TRUE)
  bad_key$key <- as.character(data$dimensions$key)
  expect_error(run(dimensions = bad_key), "dimensions$key must be 1", fixed = TRUE)
  # an item of dimensions that is not a column of df_response
  expect_error(run(df_response = data$df[, setdiff(names(data$df), c("E3", "N1"))]), "not columns of df_response: E3, N1", fixed = TRUE)
  # a text item
  text_response <- data$df
  text_response$E1 <- as.character(text_response$E1)
  expect_error(run(df_response = text_response), "the items in df_response must be numeric", fixed = TRUE)
  # nothing was written by the runs that stopped
  expect_false(file.exists(file))
})

test_that("compute_efa_cfa warns about an item without variance and fails only the dimension that has it", {
  data <- simulated_dimension()
  df <- data$df
  df$Q3 <- 3
  df$Q5 <- NA
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  run <- collect_efa_cfa(data$dimensions, df, file)

  # Q5 has no response at all (a logical NA column) and Q3 has the same response from everyone
  warning_text <- grep("no responses or the same response", run$warnings, value = TRUE)
  expect_length(warning_text, 1)
  expect_match(warning_text, "Q3, Q5", fixed = TRUE)
  # the EFA and the CFA of the dimension fail, and the function still writes the workbook
  expect_true(any(grepl("EFA of Q with 1 factor(s) failed", run$messages, fixed = TRUE)))
  expect_true(any(grepl("Skipping the CFA of Q due to an error", run$messages, fixed = TRUE)))
  expect_true(all(is.na(run$result$efa_cfa_models$F1)))
  expect_equal(ncol(run$result$cfa_scores), 0)
  expect_true(file.exists(file))
  # an item without variance has no correlation: the dimension still appears in the used_items sheet
  expect_true("Q_Q1" %in% openxlsx::read.xlsx(file, sheet = "used_items")[[1]])
})

test_that("compute_efa_cfa warns about responses outside mini to maxi and the mini and maxi arguments move that range", {
  data <- simulated_dimension()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  shifted <- data$df - 1
  file_shifted <- file.path(withr::local_tempdir(), "efa_cfa_shifted.xlsx")
  run_shifted <- collect_efa_cfa(data$dimensions, shifted, file_shifted, mini = 0, maxi = 4)
  # three items need no CFA, which keeps the next two runs short
  three <- data$dimensions[1:3, ]
  run_default <- collect_efa_cfa(three, shifted[, 1:3], file)
  run_on_scale <- shared_run("simulated")

  # data scored 0-4 are outside the default 1-5 only
  expect_false(any(grepl("outside", run_shifted$warnings)))
  expect_true(any(grepl("some responses are outside 1-5 (for example a missing-data code such as 0)", run_default$warnings, fixed = TRUE)))
  expect_false(any(grepl("outside", run_on_scale$warnings)))
  # a narrower range than the data warns with its own limits
  narrow <- collect_efa_cfa(three, data$df[, 1:3], file, mini = 2, maxi = 4)
  expect_true(any(grepl("some responses are outside 2-4", narrow$warnings, fixed = TRUE)))
  # a constant shift of the responses changes no loading, fit index or correlation of the workbook
  expect_equal(run_shifted$result$efa_cfa_models[, c("F1", "S2F1", "standardized", "fit_CFA")], run_on_scale$result$efa_cfa_models[, c("F1", "S2F1", "standardized", "fit_CFA")], tolerance = 1e-4)
  expect_equal(openxlsx::read.xlsx(file_shifted, sheet = "used_items")[[2]], openxlsx::read.xlsx(run_on_scale$file, sheet = "used_items")[[2]], tolerance = 1e-8)
})

test_that("compute_efa_cfa creates a missing folder for the workbook and replaces an existing file", {
  data <- simulated_dimension()
  data$df <- data$df[, 1:3]
  data$dimensions <- data$dimensions[1:3, ]
  file <- file.path(withr::local_tempdir(), "output", "deeper", "efa_cfa.xlsx")
  run <- collect_efa_cfa(data$dimensions, data$df, file)

  expect_true(file.exists(file))
  # a dimension of 3 items has no CFA (the random intercept model needs 4 items)
  expect_true(any(grepl("Skipping the CFA of Q: the random intercept model needs at least 4 items", run$messages, fixed = TRUE)))
  expect_equal(ncol(run$result$cfa_scores), 0)
  expect_equal(nrow(run$result$cfa_coefficients), 0)
  expect_true(all(is.na(run$result$efa_cfa_models[, c("unstandardized", "standardized", "fit_CFA")])))
  # the sheets of the CFA are not written
  expect_false(any(c("CFA_Coefficients", "CFA_RI_Coefficients", "used_items_cfa_score") %in% openxlsx::getSheetNames(file)))
  # EFA of the 3 items against psych
  efa <- psych::fa(data$df, nfactors = 1, rotate = "oblimin", fm = "ml")
  models <- run$result$efa_cfa_models
  models <- models[!is.na(models$variable), ]
  expect_equal(models$F1, round(as.numeric(efa$loadings[models$variable, 1]), 2))
  # a second run over the same path replaces the file
  writeLines("not a workbook", file)
  collect_efa_cfa(data$dimensions, data$df, file)
  expect_true("critical" %in% openxlsx::getSheetNames(file))
})

test_that("compute_efa_cfa gives the loadings and fit indices of the EFA models of psych", {
  run <- shared_run("simulated")
  df <- run$data$df
  models <- run$result$efa_cfa_models
  items <- models[!is.na(models$variable), ]
  efa <- function(nfactors) psych::fa(df, nfactors = nfactors, rotate = "oblimin", fm = "ml", residuals = TRUE)
  one <- efa(1)
  two <- efa(2)

  # Model 1 loadings, and Model 2 structure and pattern matrices, item by item
  expect_equal(items$F1, round(as.numeric(unclass(one$loadings)[items$variable, 1]), 2))
  expect_equal(items$S2F1, round(as.numeric(unclass(two$Structure)[items$variable, 1]), 2))
  expect_equal(items$S2F2, round(as.numeric(unclass(two$Structure)[items$variable, 2]), 2))
  # (a loading under 0.005 in absolute value is NA, a known problem of model_loadings: see the skipped test below)
  pattern <- unclass(two$loadings)[items$variable, ]
  shown <- abs(pattern[, 1]) >= 0.005
  expect_equal(items$P2F1[shown], round(as.numeric(pattern[shown, 1]), 2))
  shown <- abs(pattern[, 2]) >= 0.005
  expect_equal(items$P2F2[shown], round(as.numeric(pattern[shown, 2]), 2))
  # with 5 items a 3 factor model is not identified: its columns are NA
  expect_true(all(is.na(models[, c("S3F1", "S3F2", "S3F3", "P3F1", "P3F2", "P3F3", "f3_v")])))
  # fit indices of Models 1 and 2, in the order RMSEA, lower, upper, confidence level, RMS, CFI, TLI
  fit_names <- c("RMSEA", "RMSEA.CI.LOWER", "RMSEA.CI.UPPER", "RMSEA_CONF", "RMS", "CFI", "TLI")
  expect_identical(models$index[seq_along(fit_names)], fit_names)
  reference <- function(model) c(model$RMSEA[c("RMSEA", "lower", "upper", "confidence")], model$rms, model$CFI, model$TLI)
  expect_equal(models$f1_v[seq_along(fit_names)], as.numeric(reference(one)), tolerance = 1e-6)
  expect_equal(models$f2_v[seq_along(fit_names)], as.numeric(reference(two)), tolerance = 1e-6)
  # the 7 fit rows follow the 5 items in the same table (a dimension of fewer than 7 items gets extra rows)
  expect_identical(nrow(models), 7L)
  expect_equal(models$n, 1:7)
})

test_that("compute_efa_cfa gives the CFA loadings, fit indices, scores and coefficients of lavaan", {
  run <- shared_run("simulated")
  df <- run$data$df
  models <- run$result$efa_cfa_models
  items <- models[!is.na(models$variable), ]
  cfa <- lavaan::cfa("Q=~Q1 + Q2 + Q3 + Q4 + Q5", data = df, missing = "ML", meanstructure = TRUE)
  std <- lavaan::lavInspect(cfa, "std")
  est <- lavaan::lavInspect(cfa, "est")

  # Model 4: unstandardized and standardized loadings
  expect_equal(items$unstandardized, as.numeric(est$lambda[items$variable, 1]), tolerance = 1e-5)
  expect_equal(items$standardized, as.numeric(std$lambda[items$variable, 1]), tolerance = 1e-5)
  # fit indices, in the order of the workbook
  fit_names <- c("rmsea", "rmsea.ci.lower", "rmsea.ci.upper", "srmr", "cfi", "tli")
  expect_identical(models$index_cfa[1:6], toupper(fit_names))
  expect_equal(models$fit_CFA[1:6], as.numeric(lavaan::fitMeasures(cfa, fit_names)), tolerance = 1e-5)
  # scores of the factor, one per respondent
  expect_identical(names(run$result$cfa_scores), "Q")
  expect_equal(run$result$cfa_scores$Q, as.numeric(lavaan::lavPredict(cfa)[, 1]), tolerance = 1e-5)
  # loadings (lambda), residual variances (theta) and intercepts, standardized and not
  coefficients <- run$result$cfa_coefficients
  expect_false(is.unsorted(coefficients$lambda))
  coefficients <- coefficients[match(names(df), coefficients$q), ]
  expect_equal(coefficients$lambda, as.numeric(est$lambda[, 1]), tolerance = 1e-5)
  expect_equal(coefficients$lambda_std, as.numeric(std$lambda[, 1]), tolerance = 1e-5)
  expect_equal(coefficients$theta, as.numeric(diag(est$theta)), tolerance = 1e-5)
  expect_equal(coefficients$theta_std, as.numeric(diag(std$theta)), tolerance = 1e-5)
  # the intercepts are the item means (a complete data ML estimate)
  expect_equal(coefficients$intercept, as.numeric(colMeans(df)), tolerance = 1e-5)
})

test_that("compute_efa_cfa gives the loadings and fit indices of the random intercept model of lavaan", {
  run <- shared_run("simulated")
  df <- run$data$df
  models <- run$result$efa_cfa_models
  items <- models[!is.na(models$variable), ]
  syntax <- "Q=~Q1 + Q2 + Q3 + Q4 + Q5\nRI=~ 1*Q1 + 1*Q2 + 1*Q3 + 1*Q4 + 1*Q5\nRI~0*Q"
  cfa <- lavaan::cfa(syntax, data = df, missing = "ML", meanstructure = TRUE)
  expect_true(lavaan::lavInspect(cfa, "converged"))
  std <- lavaan::lavInspect(cfa, "std")
  est <- lavaan::lavInspect(cfa, "est")

  # loadings on Q (unstandardized and standardized) and on the random intercept RI
  expect_equal(items$unstandardized_RI, as.numeric(est$lambda[items$variable, "Q"]), tolerance = 1e-5)
  expect_equal(items$standardized_RI, as.numeric(std$lambda[items$variable, "Q"]), tolerance = 1e-5)
  expect_equal(items$RI_u, as.numeric(est$lambda[items$variable, "RI"]), tolerance = 1e-5)
  expect_equal(items$RI_s, as.numeric(std$lambda[items$variable, "RI"]), tolerance = 1e-5)
  # the loadings of RI are fixed to 1
  expect_equal(items$RI_u, rep(1, 5))
  fit_names <- c("rmsea", "rmsea.ci.lower", "rmsea.ci.upper", "srmr", "cfi", "tli")
  expect_equal(models$fit_CFA_RI[1:6], as.numeric(lavaan::fitMeasures(cfa, fit_names)), tolerance = 1e-5)
  # the sheet of the Model 5 coefficients is written, one row per item
  coefficients <- openxlsx::read.xlsx(run$file, sheet = "CFA_RI_Coefficients")
  expect_setequal(coefficients$q, names(df))
  expect_equal(coefficients$lambda[match(items$variable, coefficients$q)], items$unstandardized_RI, tolerance = 1e-4)
})

test_that("compute_efa_cfa shows a loading under 0.005 in absolute value in the EFA columns", {
  skip("rwf bug: model_loadings() rounds to 2 decimals before the cut of 0.001, so a loading of -0.004 (P2F1 of Q4 here) becomes NA (TODO.md, model_loadings)")
  run <- shared_run("simulated")
  models <- run$result$efa_cfa_models
  items <- models[!is.na(models$variable), ]
  two <- psych::fa(run$data$df, nfactors = 2, rotate = "oblimin", fm = "ml")
  expect_false(anyNA(items$P2F1))
  expect_equal(items$P2F1, round(as.numeric(unclass(two$loadings)[items$variable, 1]), 2))
})

test_that("compute_efa_cfa writes the EFA1F_Residuals sheet with the Model 1 residuals beyond 0.1", {
  run <- shared_run("simulated")
  one <- psych::fa(run$data$df, nfactors = 1, rotate = "oblimin", fm = "ml", residuals = TRUE)
  residuals <- one$residual
  beyond <- which(lower.tri(residuals) & abs(residuals) > 0.1, arr.ind = TRUE)
  expected <- data.frame(Q1 = rownames(residuals)[beyond[, 1]], Q2 = colnames(residuals)[beyond[, 2]], Residual = residuals[beyond])
  expected <- expected[order(abs(expected$Residual), decreasing = TRUE), ]
  sheet <- openxlsx::read.xlsx(run$file, sheet = "EFA1F_Residuals")

  # by item pair, largest residual first
  expect_gt(nrow(expected), 0)
  expect_identical(sheet$Q1, expected$Q1)
  expect_identical(sheet$Q2, expected$Q2)
  expect_equal(as.numeric(sheet$Residual), expected$Residual, tolerance = 1e-5)
  expect_identical(unique(sheet$dimension), "Q")
  expect_false(is.unsorted(rev(abs(as.numeric(sheet$Residual)))))
})

test_that("compute_efa_cfa keeps only the Model 1 residuals beyond 0.1, the largest first, over several item pairs", {
  # Q1-Q2, Q3-Q4 and Q5-Q6 share extra variance, of decreasing size: three residuals beyond 0.1, the next one is under 0.1
  df <- withr::with_seed(3, {
    n <- 400
    f <- rnorm(n)
    z <- list(rnorm(n), rnorm(n), rnorm(n))
    item <- function(loading, extra = 0, shared = 0) pmin(5, pmax(1, round(3 + loading * f + shared * extra + rnorm(n, sd = 0.8))))
    data.frame(
      Q1 = item(1, z[[1]], 0.9), Q2 = item(0.9, z[[1]], 0.9), Q3 = item(0.8, z[[2]], 0.6), Q4 = item(0.8, z[[2]], 0.6),
      Q5 = item(0.7, z[[3]], 0.35), Q6 = item(0.7, z[[3]], 0.35), Q7 = item(0.8)
    )
  })
  dimensions <- data.frame(dimension = "Q", subquestion_text = names(df), key = -1)
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  collect_efa_cfa(dimensions, df, file)
  residuals <- psych::fa(df, nfactors = 1, rotate = "oblimin", fm = "ml", residuals = TRUE)$residual
  values <- residuals[lower.tri(residuals)]
  sheet <- openxlsx::read.xlsx(file, sheet = "EFA1F_Residuals")

  # the data have residuals on both sides of 0.1 (the closest one under it is the largest of the rest)
  expect_identical(sum(abs(values) > 0.1), 3L)
  expect_lt(max(abs(values)[abs(values) <= 0.1]), 0.1)
  expect_identical(nrow(sheet), 3L)
  expect_equal(abs(as.numeric(sheet$Residual)), sort(abs(values), decreasing = TRUE)[1:3], tolerance = 1e-5)
  # each row is the pair of items that has that residual
  pair_value <- mapply(function(a, b) residuals[a, b], sheet$Q1, sheet$Q2)
  expect_equal(as.numeric(pair_value), as.numeric(sheet$Residual), tolerance = 1e-5)
})

test_that("compute_efa_cfa correlates the items and the mean scores over the available responses when some are missing", {
  data <- simulated_dimension()
  df <- data$df[, 1:3]
  df$Q1[c(3, 50, 200)] <- NA
  df$Q2[c(3, 10)] <- NA
  df$Q3[c(7, 120)] <- NA
  dimensions <- data$dimensions[1:3, ]
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  collect_efa_cfa(dimensions, df, file)

  reversed <- df
  reversed$Q3 <- 6 - reversed$Q3
  # a respondent who left an item blank is scored on the other items (respondent 3 answered only Q3)
  mean_score <- rowMeans(reversed, na.rm = TRUE)
  expected <- cor(reversed, mean_score, use = "pairwise.complete.obs")
  sheet <- openxlsx::read.xlsx(file, sheet = "used_items", colNames = FALSE)

  expect_false(anyNA(mean_score))
  expect_equal(as.numeric(sheet[[2]][-1]), as.numeric(expected), tolerance = 1e-8)
  expect_false(anyNA(as.numeric(sheet[[2]][-1])))
})

test_that("compute_efa_cfa writes the modification indices of 10 or more of the Model 4 of lavaan", {
  run <- shared_run("simulated")
  cfa <- lavaan::cfa("Q=~Q1 + Q2 + Q3 + Q4 + Q5", data = run$data$df, missing = "ML", meanstructure = TRUE)
  expected <- lavaan::modindices(cfa, minimum.value = 10, sort. = TRUE)
  sheet <- openxlsx::read.xlsx(run$file, sheet = "CFA_Modification_Indexes")

  expect_gt(nrow(expected), 0)
  expect_identical(sheet$lhs, expected$lhs)
  expect_identical(sheet$rhs, expected$rhs)
  expect_equal(as.numeric(sheet$mi), expected$mi, tolerance = 1e-4)
  expect_true(all(as.numeric(sheet$mi) >= 10))
})

test_that("compute_efa_cfa writes a modification index sheet of NA when no index reaches 10", {
  # four items of one factor with independent errors: the one factor model fits and no index reaches 10
  data <- withr::with_seed(5, {
    f <- rnorm(400)
    df <- data.frame(Q1 = f + rnorm(400), Q2 = f + rnorm(400), Q3 = f + rnorm(400), Q4 = f + rnorm(400))
    list(df = df, dimensions = data.frame(dimension = "Q", subquestion_text = names(df), key = -1))
  })
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  run <- collect_efa_cfa(data$dimensions, data$df, file, mini = -10, maxi = 10)
  cfa <- lavaan::cfa("Q=~Q1 + Q2 + Q3 + Q4", data = data$df, missing = "ML", meanstructure = TRUE)
  expect_equal(nrow(lavaan::modindices(cfa, minimum.value = 10)), 0)

  sheet <- openxlsx::read.xlsx(file, sheet = "CFA_Modification_Indexes")
  expect_identical(nrow(sheet), 1L)
  expect_identical(sheet$dimension, "Q")
  expect_true(is.na(sheet$mi))
  expect_false(any(grepl("outside", run$warnings)))
})

test_that("compute_efa_cfa writes the correlations of the items with the mean scores of the dimensions", {
  run <- shared_run("simulated")
  reversed <- run$data$df
  reversed[c("Q3", "Q5")] <- 6 - reversed[c("Q3", "Q5")]
  mean_score <- rowMeans(reversed)
  expected <- cor(reversed, mean_score)
  sheet <- openxlsx::read.xlsx(run$file, sheet = "used_items", colNames = FALSE)

  expect_identical(sheet[[1]][-1], paste0("Q_", names(reversed)))
  expect_equal(as.numeric(sheet[[2]][-1]), as.numeric(expected), tolerance = 1e-8)

  # the item pairs are sorted by the size of their correlation
  pairs <- openxlsx::read.xlsx(run$file, sheet = "used_items_item_correlation")
  item_correlation <- cor(reversed)
  expected_values <- sort(abs(item_correlation[lower.tri(item_correlation)]), decreasing = TRUE)
  expect_equal(abs(as.numeric(pairs$value)), expected_values, tolerance = 1e-8)
  first <- c(pairs$Var1[1], pairs$Var2[1])
  expect_equal(as.numeric(pairs$value[1]), item_correlation[sub("Q_", "", first[1]), sub("Q_", "", first[2])], tolerance = 1e-8)
})

test_that("compute_efa_cfa writes the correlations between dimensions of mean scores and of CFA scores", {
  run <- shared_run("ocean")
  data <- run$data
  reversed <- data$df
  reverse_items <- data$dimensions$subquestion_text[data$dimensions$key == 1]
  reversed[reverse_items] <- 6 - reversed[reverse_items]
  means <- data.frame(E = rowMeans(reversed[paste0("E", 1:4)], na.rm = TRUE), N = rowMeans(reversed[paste0("N", 1:4)], na.rm = TRUE))
  mean_sheet <- openxlsx::read.xlsx(run$file, sheet = "used_items_mean_score", colNames = FALSE)
  score_sheet <- openxlsx::read.xlsx(run$file, sheet = "used_items_cfa_score", colNames = FALSE)

  expect_identical(as.character(mean_sheet[1, -1]), c("E", "N"))
  expect_equal(as.numeric(mean_sheet[3, 2]), cor(means$E, means$N, use = "pairwise.complete.obs"), tolerance = 1e-8)
  scores <- run$result$cfa_scores
  expect_identical(names(scores), c("E", "N"))
  expect_equal(nrow(scores), nrow(data$df))
  expect_equal(as.numeric(score_sheet[3, 2]), cor(scores$E, scores$N, use = "pairwise.complete.obs"), tolerance = 1e-8)
  # the first item of each dimension is scored as it is, so the CFA scores follow the mean scores
  expect_gt(cor(scores$E, means$E, use = "pairwise.complete.obs"), 0.9)
  expect_gt(cor(scores$N, means$N, use = "pairwise.complete.obs"), 0.9)
})

test_that("compute_efa_cfa writes the numbers of its sheets with two decimals", {
  run <- shared_run("simulated")
  wb <- openxlsx::loadWorkbook(run$file)
  # the number format of a cell such as "E2", from the style objects of the workbook
  format_code <- function(sheet, dims) {
    col <- match(gsub("[0-9]", "", dims), LETTERS)
    row <- as.integer(gsub("[A-Z]", "", dims))
    codes <- character()
    for (style in wb$styleObjects) {
      if (style$sheet == sheet && any(style$rows == row & style$cols == col)) {
        codes <- c(codes, style$style$numFmt$formatCode)
      }
    }
    return(codes)
  }

  # column E of critical is F1 (row 2 is the first item), column D of CFA_Coefficients is lambda_std
  # (the sheets start in column B, so each column is one to the right of its position in the data frame)
  expect_identical(format_code("critical", "E2"), "#0.00")
  expect_identical(format_code("CFA_Coefficients", "D2"), "#0.00")
  expect_identical(format_code("EFA1F_Residuals", "E2"), "#0.00")
  expect_identical(format_code("CFA_Modification_Indexes", "F2"), "#0.00")
})

test_that("compute_efa_cfa leaves out the whole CFA of a dimension whose Model 4 does not converge", {
  data <- simulated_dimension()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  cfa <- lavaan::cfa
  local_mocked_bindings(cfa = function(model, ...) {
    if (!grepl("RI=~", model, fixed = TRUE)) {
      return(cfa(model, ..., control = list(iter.max = 1)))
    }
    cfa(model, ...)
  }, .package = "lavaan")
  run <- collect_efa_cfa(data$dimensions, data$df, file)

  expect_true(any(grepl("Skipping the CFA of Q due to an error: the CFA did not converge", run$messages, fixed = TRUE)))
  expect_equal(ncol(run$result$cfa_scores), 0)
  expect_true(all(is.na(run$result$efa_cfa_models[, c(model_4_columns, model_5_columns)])))
  # the EFA of the dimension is kept
  expect_false(anyNA(run$result$efa_cfa_models$F1[1:5]))
})
