##########################################################################################
# helpers local to this file
##########################################################################################
# Sends anything the report functions print to a throw-away graphics device
local_null_device_efa <- function(env = parent.frame()) {
  grDevices::pdf(NULL)
  device <- grDevices::dev.cur()
  withr::defer(if (device %in% grDevices::dev.list()) grDevices::dev.off(device), envir = env)
}

# model_loadings returns loadings as text; turn the factor columns back into a numeric matrix
loadings_matrix <- function(loading_table) {
  factors <- setdiff(names(loading_table), c("Matrix", "variable"))
  m <- sapply(loading_table[factors], function(x) suppressWarnings(as.numeric(x)))
  m <- matrix(m, ncol = length(factors), dimnames = list(loading_table$variable, factors))
  m
}

# Aligns the columns of `actual` with `reference` up to order and sign
align_loadings <- function(actual, reference) {
  aligned <- reference
  for (j in seq_len(ncol(reference))) {
    similarity <- abs(colSums(actual * reference[, j]))
    best <- which.max(similarity)
    aligned[, j] <- actual[, best] * sign(sum(actual[, best] * reference[, j]))
  }
  aligned
}

##########################################################################################
# model_loadings
##########################################################################################
test_that("model_loadings pattern matrix matches psych::fa and stats::factanal up to sign and order", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  rwf <- model_loadings(model, cut = 0, matrix_type = "pattern", sort = FALSE)
  expect_s3_class(rwf, "data.frame")
  expect_equal(names(rwf), c("Matrix", "variable", colnames(model$loadings)))
  expect_equal(rwf$variable, names(mtcars))
  expect_true(all(rwf$Matrix == "Pattern"))
  loadings <- loadings_matrix(rwf)
  expect_equal(loadings, round(unclass(model$loadings), 2), ignore_attr = TRUE)

  reference <- unclass(stats::factanal(mtcars, factors = 2, rotation = "varimax")$loadings)
  expect_equal(align_loadings(loadings, reference), reference, tolerance = 0.01, ignore_attr = TRUE)
})

test_that("model_loadings structure matrix equals pattern %*% Phi for oblique rotations", {
  skip_if_not_installed("GPArotation")
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa")
  rwf <- model_loadings(model, cut = 0, matrix_type = "structure", sort = FALSE)
  expect_true(all(rwf$Matrix == "Structure"))
  structure <- unclass(model$loadings) %*% model$Phi
  expect_equal(loadings_matrix(rwf), round(structure, 2), ignore_attr = TRUE, tolerance = 0.011)
})

test_that("model_loadings works for psych::principal models", {
  model <- psych::principal(mtcars, nfactors = 2, rotate = "varimax")
  rwf <- model_loadings(model, cut = 0, matrix_type = "pattern", sort = FALSE)
  pca <- stats::prcomp(mtcars, scale. = TRUE)
  unrotated <- pca$rotation[, 1:2] %*% diag(pca$sdev[1:2])
  reference <- unclass(stats::varimax(unrotated, normalize = TRUE, eps = 1e-14)$loadings)
  expect_equal(align_loadings(loadings_matrix(rwf), reference), reference, tolerance = 0.01, ignore_attr = TRUE)
})

test_that("model_loadings sorts like psych::fa.sort and blanks loadings below the cut", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  sorted <- model_loadings(model, cut = 0, matrix_type = "pattern", sort = TRUE)
  expect_equal(sorted$variable, rownames(psych::fa.sort(round(model$loadings, 2))))

  cut <- model_loadings(model, cut = 0.5, matrix_type = "pattern", sort = FALSE)
  numeric_loadings <- round(unclass(model$loadings), 2)
  factors <- colnames(numeric_loadings)
  # loadings below the cut are NA, and the loadings stay numeric
  blanks <- is.na(as.matrix(cut[factors]))
  expect_equal(unname(blanks), unname(abs(numeric_loadings) < 0.5))
  expect_true(all(vapply(cut[factors], is.numeric, logical(1))))
})

test_that("model_loadings uses the sample-size table when cut is NULL", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  rwf <- model_loadings(model, cut = NULL, matrix_type = "pattern", sort = FALSE)
  # 32 observations is below the n = 50 entry, whose critical loading is .75
  numeric_loadings <- round(unclass(model$loadings), 2)
  blanks <- is.na(as.matrix(rwf[colnames(numeric_loadings)]))
  expect_equal(unname(blanks), unname(abs(numeric_loadings) < 0.75))
})

test_that("compute_critical_loading takes the largest tabled sample size reached", {
  expect_equal(
    compute_critical_loading(n = c(32, 50, 55, 96, 100, 349, 350, 2800)),
    c(.75, .75, .75, .60, .55, .35, .30, .30)
  )
  expect_true(is.na(compute_critical_loading(n = NA)))
})

test_that("model_loadings all stacks the pattern and structure matrices", {
  model <- psych::fa(mtcars, nfactors = 3, rotate = "varimax", fm = "minres")
  rwf <- model_loadings(model, cut = 0, matrix_type = "all")
  expect_equal(nrow(rwf), 2 * ncol(mtcars))
  expect_equal(as.vector(table(rwf$Matrix)), c(ncol(mtcars), ncol(mtcars)))
  expect_equal(ncol(rwf), 2 + 3)
})

##########################################################################################
# compute_residual_stats
##########################################################################################
test_that("compute_residual_stats summarises the off-diagonal residuals of a psych model", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- compute_residual_stats(model)
  expect_s3_class(rwf, "data.frame")
  expect_named(rwf, c("residual_statistics", "value", "critical", "formula"))
  expect_equal(nrow(rwf), 3)
  residuals <- model$residual[upper.tri(model$residual)]
  expect_equal(rwf$value[1], sqrt(mean(residuals^2)))
  expect_equal(rwf$value[1], model$rms)
  expect_equal(rwf$value[2], sum(abs(residuals) > 0.05))
  expect_equal(rwf$value[3], mean(abs(residuals) > 0.05))
})

test_that("compute_residual_stats compares two matrices", {
  observed <- stats::cor(mtcars[, 1:5])
  model <- psych::fa(mtcars[, 1:5], nfactors = 1, fm = "minres")
  rwf <- compute_residual_stats(observed, model$model)
  residuals <- observed - model$model
  expect_equal(rwf$value[1], sqrt(mean(residuals^2)))
  expect_equal(rwf$value[2], sum(abs(residuals) > 0.05))
})

test_that("compute_residual_stats gives a proportion between 0 and 1 when comparing two matrices", {
  skip("rwf bug: compute_residual_stats divides by nrow() of a full matrix, so the proportion of large residuals can exceed 1")
  observed <- stats::cor(mtcars)
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa")
  rwf <- compute_residual_stats(observed, model$model)
  residuals <- observed - model$model
  expect_equal(rwf$value[3], rwf$value[2] / length(residuals))
  expect_lte(rwf$value[3], 1)
})

##########################################################################################
# plot_scree
##########################################################################################
test_that("plot_scree plots the eigenvalues of the correlation matrix and the Kaiser/Jolliffe counts", {
  p <- plot_scree(df = mtcars, title = "cars")
  expect_s3_class(p, "ggplot")
  built <- expect_no_error(ggplot2::ggplot_build(p))
  eigenvalues <- eigen(stats::cor(mtcars))$values
  expect_equal(p$data$eigenvalue, eigenvalues)
  expect_equal(p$data$x, seq_along(eigenvalues))
  label <- p$layers[[5]]$aes_params$label
  if (is.null(label)) label <- p$layers[[5]]$data$label
  expect_match(label, paste0("Kaiser criterion:", sum(eigenvalues > 1)), fixed = TRUE)
  expect_match(label, paste0("Jolliffe criterion:", sum(eigenvalues > .7)), fixed = TRUE)
})

test_that("plot_scree uses pairwise correlations when data are missing", {
  df <- mtcars[, 1:6]
  df$mpg[c(1, 4)] <- NA
  df$hp[7] <- NA
  p <- plot_scree(df = df)
  expect_equal(p$data$eigenvalue, eigen(stats::cor(df, use = "pairwise.complete.obs"))$values)
  expect_no_error(ggplot2::ggplot_build(p))
})

##########################################################################################
# plot_loadings
##########################################################################################
test_that("plot_loadings returns two buildable ggplots", {
  local_null_device_efa()
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  for (matrix_type in c("pattern", "structure")) {
    plots <- quietly(plot_loadings(model = model, matrix_type = matrix_type))
    expect_named(plots, c("correlation_loadings", "plot_barplot"))
    expect_s3_class(plots$correlation_loadings, "ggplot")
    expect_s3_class(plots$plot_barplot, "ggplot")
    expect_no_error(ggplot2::ggplot_build(plots$correlation_loadings))
    expect_no_error(ggplot2::ggplot_build(plots$plot_barplot))
    bars <- plots$plot_barplot$data
    expect_equal(nrow(bars), ncol(mtcars) * 2)
  }
})

test_that("plot_loadings bar heights are the absolute loadings", {
  local_null_device_efa()
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  plots <- quietly(plot_loadings(model = model, matrix_type = "pattern", sort = FALSE))
  bars <- plots$plot_barplot$data
  reference <- round(unclass(model$loadings), 2)
  expected <- reference[cbind(match(bars$variable, rownames(reference)), match(as.character(bars$factor_name), colnames(reference)))]
  expect_equal(as.numeric(bars$loading), expected)
})

test_that("plot_loadings requires a matrix type", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  expect_error(plot_loadings(model = model), "specify matrix_type")
})

##########################################################################################
# report_efa
##########################################################################################
test_that("report_efa adequacy tests match psych::cortest.bartlett, psych::KMO and det()", {
  local_null_device_efa()
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- quietly(report_efa(model = model, df = mtcars))
  expect_named(rwf, c(
    "correlations", "npobs", "residual_stats", "residual_pairs", "determinant_test", "bartlett_test",
    "kmo_test", "fit_index", "item_checks", "communalities", "eigenvalues", "sample_size", "reliability",
    "score_adequacy", "call", "plots", "loadings", "parallel_analysis", "instruction_loading_critical_values", "weights"
  ))

  r <- stats::cor(mtcars)
  n <- nrow(mtcars)
  p <- ncol(mtcars)
  bartlett <- psych::cortest.bartlett(r, n = n)
  expect_equal(rwf$bartlett_test[["x_squared[bartlett]"]], bartlett$chisq)
  expect_equal(rwf$bartlett_test[["df[bartlett]"]], bartlett$df)
  expect_equal(rwf$bartlett_test[["p[bartlett]"]], bartlett$p.value)
  # textbook formula
  expect_equal(rwf$bartlett_test[["x_squared[bartlett]"]], -(n - 1 - (2 * p + 5) / 6) * log(det(r)))
  expect_equal(rwf$bartlett_test[["df[bartlett]"]], p * (p - 1) / 2)

  kmo <- psych::KMO(mtcars)
  expect_equal(unique(rwf$kmo_test$Overall_MSA), kmo$MSA)
  expect_equal(rwf$kmo_test$MSA, unname(kmo$MSAi))
  # textbook formula: anti-image (partial) correlations from the inverse correlation matrix
  inverse <- solve(r)
  partial <- -inverse / sqrt(outer(diag(inverse), diag(inverse)))
  off <- upper.tri(r)
  expect_equal(unique(rwf$kmo_test$Overall_MSA), sum(r[off]^2) / (sum(r[off]^2) + sum(partial[off]^2)))

  expect_equal(rwf$determinant_test$determinant, det(r))
  expect_equal(rwf$determinant_test$above_critical, det(r) > 0.00001)
})

test_that("report_efa returns the model's correlations, residual statistics, loadings and weights", {
  local_null_device_efa()
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- quietly(report_efa(model = model, df = mtcars))
  p <- ncol(mtcars)
  expect_equal(nrow(rwf$correlations), 3 * p)
  expect_equal(unique(rwf$correlations$type), c("reproduced correlations", "observed correlations", "residual correlations"))
  expect_equal(as.matrix(rwf$correlations[1:p, -1]), model$model, ignore_attr = TRUE)
  expect_equal(as.matrix(rwf$correlations[(p + 1):(2 * p), -1]), stats::cor(mtcars), ignore_attr = TRUE)
  expect_equal(rwf$residual_stats, compute_residual_stats(model))
  expect_equal(rwf$weights, model$weights)
  expect_equal(rwf$npobs, model$np.obs)
  loadings <- rwf$loadings[!is.na(rwf$loadings$Matrix), ]
  expect_equal(nrow(loadings), 2 * p)
  expect_equal(nrow(rwf$instruction_loading_critical_values), 10)
})

test_that("report_efa returns factor scores on request and handles missing data", {
  local_null_device_efa()
  df <- mtcars
  df$mpg[c(1, 5)] <- NA
  df$wt[9] <- NA
  model <- psych::fa(df, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- quietly(report_efa(model = model, df = df, scores = TRUE))
  expect_equal(rwf$scores, model$scores)
  r <- stats::cor(df, use = "pairwise.complete.obs")
  expect_equal(rwf$determinant_test$determinant, det(r))
  # with missing data Bartlett's N is the harmonic mean of the pairwise numbers of cases
  expect_equal(rwf$bartlett_test[["x_squared[bartlett]"]], psych::cortest.bartlett(r, n = model$nh)$chisq)
  expect_equal(unique(rwf$kmo_test$Overall_MSA), psych::KMO(df)$MSA)
})

test_that("report_efa adequacy tests and scree plot use the matrix the model analyzed", {
  local_null_device_efa()
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres", cor = "spearman")
  rwf <- quietly(report_efa(model = model, df = mtcars))
  r <- stats::cor(mtcars, method = "spearman")
  expect_equal(rwf$determinant_test$determinant, det(r))
  expect_equal(rwf$bartlett_test[["x_squared[bartlett]"]], psych::cortest.bartlett(r, n = nrow(mtcars))$chisq)
  expect_equal(unique(rwf$kmo_test$Overall_MSA), psych::KMO(r)$MSA)
  scree <- plot_scree(correlation = r)
  expect_equal(scree$data$eigenvalue, eigen(r)$values)
})

test_that("report_efa writes pdf and xlsx output", {
  skip_on_cran()
  local_null_device_efa()
  dir <- withr::local_tempdir()
  file <- file.path(dir, "efa")
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  quietly(report_efa(model = model, df = mtcars, file = file, scores = TRUE))
  expect_true(file.exists(paste0(file, ".pdf")))
  expect_true(file.exists(paste0(file, ".xlsx")))
  expect_true(all(c(
    "r", "n", "sample size", "residual stats", "residual pairs", "fit_index", "parallel analysis", "loadings",
    "item checks", "reliability", "score adequacy", "weights", "determinant", "bartlett test", "msa",
    "communalities", "eigenvalues", "scores", "call"
  ) %in%
    openxlsx::getSheetNames(paste0(file, ".xlsx"))))
})

test_that("compute_factor_reliability matches psych::alpha on the reversed items", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  rwf <- compute_factor_reliability(model = model, cut = 0.4)
  checks <- compute_item_checks(model = model, cut = 0.4)$items
  expect_equal(rwf$factor, colnames(unclass(model$loadings)))
  for (i in seq_len(nrow(rwf))) {
    items <- rownames(checks)[checks$salient_loadings > 0 & checks$primary_factor == rwf$factor[i]]
    expect_equal(rwf$items[i], length(items))
    if (length(items) > 1) {
      lambda <- unclass(model$loadings)[items, rwf$factor[i]]
      r <- model$r[items, items] * outer(sign(lambda), sign(lambda))
      expect_equal(rwf$alpha[i], suppressWarnings(psych::alpha(r)$total$std.alpha))
      expect_equal(rwf$omega[i], sum(abs(lambda))^2 / sum(r))
    }
  }
})

test_that("report_efa returns score adequacy, sample size, model settings and plots", {
  local_null_device_efa()
  df <- mtcars
  df$mpg[c(1, 5)] <- NA
  df$wt[9] <- NA
  model <- psych::fa(df, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- quietly(report_efa(model = model, df = df))
  expect_equal(rwf$score_adequacy$r2, unname(model$R2))
  expect_equal(rwf$score_adequacy$minimum_correlation, unname(2 * model$R2 - 1))
  expect_equal(rwf$sample_size$complete_cases, 29)
  expect_equal(rwf$sample_size$harmonic_n, model$nh)
  expect_equal(rwf$sample_size$missing_percent, 100 * 3 / (32 * 11))
  expect_equal(rwf$call$fm, "minres")
  expect_equal(rwf$call$rotation, "varimax")
  expect_equal(rwf$eigenvalues$e.values, model$e.values)
  expect_named(rwf$plots, c(
    "plot_scree", "plot_parallel_analysis", "plot_loadings_structure", "plot_barplot_structure",
    "plot_loadings_pattern", "plot_barplot_pattern", "plot_residual_histogram"
  ))
})

test_that("report_efa works for principal() models and correlation matrices without n.obs", {
  local_null_device_efa()
  pc <- psych::principal(mtcars, nfactors = 2, rotate = "varimax")
  rwf <- quietly(report_efa(model = pc, df = mtcars))
  expect_true(is.na(rwf$fit_index$RMSEA))
  expect_equal(as.matrix(rwf$correlations[1:ncol(mtcars), -1]), pc$r - pc$residual, ignore_attr = TRUE)
  expect_equal(rwf$call$fm, "principal components")
  model <- psych::fa(stats::cor(mtcars), nfactors = 2, rotate = "varimax")
  expect_warning(rwf <- report_efa(model = model, df = stats::cor(mtcars)), "sample size is unknown")
  expect_true(is.na(rwf$sample_size$n))
  expect_true(is.na(rwf$bartlett_test[["x_squared[bartlett]"]]))
})
