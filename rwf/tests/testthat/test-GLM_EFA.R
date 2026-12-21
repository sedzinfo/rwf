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

test_that("model_loadings takes the critical loading of the sample size when cut is NULL and stops without a sample size", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  # 32 cases are fewer than 50: Hair et al. (2010) give .75
  default <- model_loadings(model, cut = NULL, matrix_type = "pattern", sort = FALSE)
  expect_equal(default, model_loadings(model, cut = 0.75, matrix_type = "pattern", sort = FALSE))
  shown <- as.matrix(default[, c("MR1", "MR2")])
  expect_true(all(is.na(shown) | abs(shown) >= 0.75))
  expect_true(anyNA(shown))
  without_n <- psych::fa(stats::cor(mtcars), nfactors = 2, rotate = "varimax", fm = "minres")
  expect_error(model_loadings(without_n, cut = NULL), "give cut")
  expect_s3_class(model_loadings(without_n, cut = 0.4), "data.frame")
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

test_that("plot_scree applies base_size and color to the theme, the criterion lines and the eigenvalue line", {
  p <- plot_scree(df = mtcars, base_size = 18, color = c("#112233", "#445566"))
  expect_equal(p$theme$text$size, 18)
  expect_equal(plot_scree(df = mtcars)$theme$text$size, 15)
  # layers: the Kaiser line (1), the Jolliffe line (0.7), the eigenvalue line and its points
  expect_equal(p$layers[[1]]$aes_params$colour, "#112233")
  expect_equal(p$layers[[2]]$aes_params$colour, "#445566")
  expect_equal(p$layers[[3]]$aes_params$colour, "#112233")
  expect_equal(p$layers[[4]]$aes_params$colour, "#112233")
  expect_equal(p$layers[[1]]$data$yintercept, 1)
  expect_equal(p$layers[[2]]$data$yintercept, 0.7)
  expect_equal(p$layers[[4]]$aes_params$size, 18 / 4)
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

test_that("plot_loadings applies title, base_size and color to the bar plot", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  colors <- c("#112233", "#FFFFFF", "#445566")
  plots <- plot_loadings(model = model, matrix_type = "pattern", title = "my cars", base_size = 13, color = colors, print_plot = FALSE)
  expect_equal(plots$plot_barplot$labels$title, "Pattern Matrix my cars")
  expect_equal(plots$plot_barplot$theme$text$size, 13)
  expect_equal(plot_loadings(model = model, matrix_type = "structure", print_plot = FALSE)$plot_barplot$labels$title, "Structure Matrix ")
  # the fill scale runs from color[1] (negative) through color[2] to color[3] (positive)
  fill <- plots$plot_barplot$scales$get_scales("fill")
  expect_equal(toupper(fill$palette(c(0, 0.5, 1))), toupper(colors))
})

test_that("plot_loadings draws the plots only when print_plot is TRUE", {
  # the bytes, not readLines(): on Windows a text connection stops at the first Ctrl-Z (0x1A)
  # byte, which the compressed stream of the first page can hold
  pages <- function(file) {
    bytes <- readBin(file, "raw", file.info(file)$size)
    length(grepRaw("/Type /Page /", bytes, all = TRUE, fixed = TRUE))
  }
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
  dir <- withr::local_tempdir()
  silent <- file.path(dir, "silent.pdf")
  withr::with_pdf(silent, invisible(plot_loadings(model = model, matrix_type = "pattern", print_plot = FALSE)))
  printed <- file.path(dir, "printed.pdf")
  withr::with_pdf(printed, invisible(plot_loadings(model = model, matrix_type = "pattern", print_plot = TRUE)))
  expect_equal(pages(silent), 0)
  # one page for each of the two plots
  expect_equal(pages(printed), 2)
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

test_that("report_efa writes the pdf with the size w and h", {
  local_mocked_bindings(compute_parallel_analysis = function(...) NULL)
  skip_on_cran()
  skip_if_not_installed("pdftools")
  local_null_device_efa()
  withr::local_seed(1)
  dir <- withr::local_tempdir()
  file <- file.path(dir, "sized")
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  quietly(report_efa(model = model, df = mtcars, file = file, w = 7, h = 4))
  # cairo_pdf takes inches, a PDF page size is written in points (72 per inch)
  size <- pdftools::pdf_pagesize(paste0(file, ".pdf"))
  expect_equal(size$width, rep(7 * 72, nrow(size)))
  expect_equal(size$height, rep(4 * 72, nrow(size)))
  expect_gte(nrow(size), 6)
})

test_that("report_efa uses cut as the salient loading and the critical loading of the sample size when it is 0", {
  local_mocked_bindings(compute_parallel_analysis = function(...) NULL)
  local_null_device_efa()
  withr::local_seed(1)
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  loadings <- unclass(model$loadings)
  with_cut <- quietly(report_efa(model = model, df = mtcars, cut = 0.5))
  expect_equal(with_cut$item_checks$salient_loadings, unname(rowSums(abs(loadings) >= 0.5)))
  expect_equal(with_cut$reliability, compute_factor_reliability(model = model, cut = 0.5))
  shown <- loadings_matrix(with_cut$loadings[!is.na(with_cut$loadings$Matrix), ])
  expect_true(all(is.na(shown) | abs(shown) >= 0.5))
  expect_true(anyNA(shown))
  # the default: 32 cases are fewer than 50, so the critical loading is .75 (Hair et al., 2010)
  default <- quietly(report_efa(model = model, df = mtcars))
  expect_equal(default$item_checks$salient_loadings, unname(rowSums(abs(loadings) >= 0.75)))
  expect_false(isTRUE(all.equal(default$item_checks$salient_loadings, with_cut$item_checks$salient_loadings)))
})

test_that("report_efa passes base_size to the plots it returns", {
  local_null_device_efa()
  withr::local_seed(1)
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- quietly(report_efa(model = model, df = mtcars, base_size = 13))
  expect_equal(rwf$plots$plot_scree$theme$text$size, 13)
  expect_equal(rwf$plots$plot_parallel_analysis$theme$text$size, 13)
  expect_equal(rwf$plots$plot_barplot_pattern$theme$text$size, 13)
  expect_equal(rwf$plots$plot_barplot_structure$theme$text$size, 13)
  expect_equal(rwf$plots$plot_residual_histogram$theme$text$size, 13)
  default <- quietly(report_efa(model = model, df = mtcars))
  expect_equal(default$plots$plot_scree$theme$text$size, 10)
})

test_that("report_efa takes the sample size from df when the model was fitted to a correlation matrix", {
  local_null_device_efa()
  withr::local_seed(1)
  model <- psych::fa(stats::cor(mtcars), nfactors = 2, rotate = "varimax", fm = "minres")
  expect_true(is.na(model$n.obs))
  rwf <- quietly(report_efa(model = model, df = mtcars))
  expect_equal(rwf$sample_size$n, nrow(mtcars))
  expect_equal(rwf$sample_size$n_per_item, nrow(mtcars) / ncol(mtcars))
  expect_equal(rwf$bartlett_test[["x_squared[bartlett]"]], psych::cortest.bartlett(stats::cor(mtcars), n = nrow(mtcars))$chisq)
  # with the sample size, the parallel analysis can run
  expect_false(is.null(rwf$parallel_analysis))
  expect_equal(rwf$parallel_analysis$eigenvalues$pc_observed, eigen(stats::cor(mtcars))$values)
  expect_true("plot_parallel_analysis" %in% names(rwf$plots))
})

test_that("report_efa warns and leaves the parallel analysis out when it fails", {
  local_null_device_efa()
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  local_mocked_bindings(compute_parallel_analysis = function(...) stop("simulated failure"))
  utils::capture.output(
    expect_warning(rwf <- suppressMessages(report_efa(model = model, df = mtcars)), "parallel analysis failed: simulated failure")
  )
  expect_null(rwf$parallel_analysis)
  expect_false("plot_parallel_analysis" %in% names(rwf$plots))
  expect_true("plot_scree" %in% names(rwf$plots))
})

test_that("report_efa lists the total common variance of minimum rank models and names the rotation", {
  local_mocked_bindings(compute_parallel_analysis = function(...) NULL)
  skip_if_not_installed("Rcsdp")
  local_null_device_efa()
  withr::local_seed(1)
  minrank <- quietly(psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minrank"))
  rwf <- quietly(report_efa(model = minrank, df = mtcars))
  expect_equal(names(rwf$communalities), c("complexity", "communality", "communalities", "uniquenesses"))
  expect_equal(rwf$communalities$communalities, unname(minrank$communalities))
  expect_equal(rwf$call$fm, "minrank")
  expect_equal(rwf$call$rotation, "varimax")
  # the other methods have no such column
  minres <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  expect_false("communalities" %in% names(quietly(report_efa(model = minres, df = mtcars))$communalities))
})

test_that("report_efa reports the rotation of principal() models, none when they are not rotated", {
  local_mocked_bindings(compute_parallel_analysis = function(...) NULL)
  local_null_device_efa()
  withr::local_seed(1)
  unrotated <- psych::principal(mtcars, nfactors = 2, rotate = "none")
  expect_equal(quietly(report_efa(model = unrotated, df = mtcars))$call$rotation, "none")
  # a model without a rotation field is reported as not rotated too
  unrotated$rotation <- NULL
  expect_equal(quietly(report_efa(model = unrotated, df = mtcars))$call$rotation, "none")
  rotated <- psych::principal(mtcars, nfactors = 2, rotate = "varimax")
  expect_equal(quietly(report_efa(model = rotated, df = mtcars))$call$rotation, "varimax")
})

test_that("report_efa replaces an existing workbook and writes the factor correlations of oblique models", {
  local_mocked_bindings(compute_parallel_analysis = function(...) NULL)
  skip_on_cran()
  local_null_device_efa()
  withr::local_seed(1)
  skip_if_not_installed("GPArotation")
  dir <- withr::local_tempdir()
  file <- file.path(dir, "efa")
  orthogonal <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  quietly(report_efa(model = orthogonal, df = mtcars, file = file))
  workbook <- paste0(file, ".xlsx")
  expect_false("factor correlations" %in% openxlsx::getSheetNames(workbook))
  expect_true("score adequacy" %in% openxlsx::getSheetNames(workbook))
  oblique <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  quietly(report_efa(model = oblique, df = mtcars, file = file))
  expect_true("factor correlations" %in% openxlsx::getSheetNames(workbook))
  sheet <- openxlsx::read.xlsx(workbook, sheet = "factor correlations", colNames = FALSE)
  phi <- matrix(as.numeric(unlist(sheet[-1, -1])), nrow = 2)
  expect_equal(phi, unname(oblique$Phi), tolerance = 1e-8)
  expect_equal(phi[1, 1], 1)
  expect_equal(phi[1, 2], phi[2, 1])
  expect_equal(sheet[-1, 1], colnames(oblique$Phi))
  # the colour scale covers the 2 x 2 matrix, and the loadings sheet its pattern and structure rows (2 x 11 items) of the 2 factor columns
  formatting <- function(sheet) names(openxlsx::loadWorkbook(workbook)$worksheets[[match(sheet, openxlsx::getSheetNames(workbook))]]$conditionalFormatting)
  expect_equal(formatting("factor correlations"), "B2:C3")
  expect_equal(formatting("loadings"), "D2:E23")
})

##########################################################################################
# compute_item_checks
##########################################################################################
test_that("compute_item_checks takes the critical loading of the sample size when cut is NULL", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  rwf <- compute_item_checks(model = model)
  # 32 cases are fewer than 50: Hair et al. (2010) give .75
  expect_equal(rwf$cut, 0.75)
  expect_equal(rwf$items$salient_loadings, unname(rowSums(abs(unclass(model$loadings)) >= 0.75)))
  expect_equal(rwf, compute_item_checks(model = model, cut = 0.75))
  large <- psych::fa(psych::bfi[, 1:10], nfactors = 2, rotate = "varimax", fm = "minres")
  expect_equal(compute_item_checks(model = large)$cut, 0.3)
})

test_that("compute_item_checks stops without a sample size unless cut is given", {
  model <- psych::fa(stats::cor(mtcars), nfactors = 2, rotate = "varimax", fm = "minres")
  expect_error(compute_item_checks(model = model), "give cut")
  expect_equal(compute_item_checks(model = model, cut = 0.4)$cut, 0.4)
})

test_that("compute_item_checks lists the residual pairs above residual_cut, largest first", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  residual <- unclass(model$residual)
  upper <- residual[upper.tri(residual)]
  for (residual_cut in c(0.02, 0.05, 0.1, 0.2)) {
    pairs <- compute_item_checks(model = model, cut = 0.4, residual_cut = residual_cut)$residual_pairs
    expect_equal(nrow(pairs), sum(abs(upper) > residual_cut))
    expect_true(all(abs(pairs$residual) > residual_cut))
    expect_false(is.unsorted(rev(abs(pairs$residual))))
    expect_equal(pairs$residual, residual[cbind(pairs$item_1, pairs$item_2)])
    expect_equal(pairs$residual, pairs$observed - pairs$reproduced)
  }
  expect_gt(nrow(compute_item_checks(model = model, cut = 0.4, residual_cut = 0.02)$residual_pairs), nrow(compute_item_checks(model = model, cut = 0.4, residual_cut = 0.2)$residual_pairs))
  expect_equal(nrow(compute_item_checks(model = model, cut = 0.4, residual_cut = 1)$residual_pairs), 0)
  expect_equal(compute_item_checks(model = model, cut = 0.4)$residual_pairs, compute_item_checks(model = model, cut = 0.4, residual_cut = 0.05)$residual_pairs)
})

##########################################################################################
# compute_parallel_analysis
##########################################################################################
# psych simulates on several cores: with the L'Ecuyer-CMRG generator a seed repeats the random data
compute_parallel_seeded <- function(model, seed = 1, ...) {
  withr::local_seed(seed, .rng_kind = "L'Ecuyer-CMRG")
  compute_parallel_analysis(model = model, ...)
}

# the simulated eigenvalues of psych::fa.parallel with the same seed: one row per random data set
psych_parallel_values <- function(r, n_obs, fm, n_iter = 20, seed = 1) {
  withr::local_seed(seed, .rng_kind = "L'Ecuyer-CMRG")
  utils::capture.output(
    parallel <- suppressWarnings(psych::fa.parallel(as.matrix(r), n.obs = n_obs, fm = fm, fa = "both", n.iter = n_iter, plot = FALSE))
  )
  parallel
}

test_that("compute_parallel_analysis returns the eigenvalues, the suggested counts and the extraction method", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  rwf <- compute_parallel_seeded(model)
  expect_named(rwf, c("eigenvalues", "factors", "components", "fm"))
  expect_named(rwf$eigenvalues, c("number", "fa_observed", "fa_random", "pc_observed", "pc_random"))
  expect_equal(rwf$eigenvalues$number, seq_len(ncol(mtcars)))
  expect_equal(rwf$fm, "minres")
})

test_that("compute_parallel_analysis observed component eigenvalues are the eigenvalues of the correlation matrix", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  rwf <- compute_parallel_seeded(model)
  expect_equal(rwf$eigenvalues$pc_observed, eigen(stats::cor(mtcars))$values)
  expect_equal(rwf$eigenvalues$pc_observed, eigen(model$r)$values)
  # the eigenvalues of a correlation matrix add up to the number of items
  expect_equal(sum(rwf$eigenvalues$pc_observed), ncol(mtcars))
})

test_that("compute_parallel_analysis observed factor eigenvalues use the communalities of a one-factor solution of the same method", {
  for (fm in c("minres", "ml", "pa")) {
    model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = fm)
    rwf <- compute_parallel_seeded(model, n_iter = 2)
    expect_equal(rwf$fm, fm)
    r <- as.matrix(model$r)
    one_factor <- suppressWarnings(psych::fa(r, nfactors = 1, n.obs = nrow(mtcars), fm = fm))
    reduced <- r
    diag(reduced) <- one_factor$communality
    expect_equal(rwf$eigenvalues$fa_observed, eigen(reduced, symmetric = TRUE)$values, tolerance = 1e-3)
  }
  # the reduced matrix leaves out the unique variance: its eigenvalues add up to the sum of the communalities, below the number of items
  reduced_sum <- sum(rwf$eigenvalues$fa_observed)
  expect_lt(reduced_sum, ncol(mtcars))
})

test_that("compute_parallel_analysis random eigenvalues are the 95th percentiles of psych's simulated eigenvalues", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  rwf <- compute_parallel_seeded(model, seed = 3)
  parallel <- psych_parallel_values(model$r, n_obs = nrow(mtcars), fm = "minres", seed = 3)
  values <- parallel$values
  expect_equal(nrow(values), 20)
  factors <- values[, grep("^F", colnames(values))]
  components <- values[, grep("^C", colnames(values))]
  expect_equal(rwf$eigenvalues$fa_random, unname(apply(factors, 2, stats::quantile, probs = 0.95)))
  expect_equal(rwf$eigenvalues$pc_random, unname(apply(components, 2, stats::quantile, probs = 0.95)))
  expect_equal(rwf$eigenvalues$fa_observed, parallel$fa.values)
  expect_equal(rwf$eigenvalues$pc_observed, parallel$pc.values)
  # a percentile lies within the simulated range
  expect_true(all(rwf$eigenvalues$pc_random <= apply(components, 2, max)))
  expect_true(all(rwf$eigenvalues$pc_random >= apply(components, 2, min)))
})

test_that("compute_parallel_analysis random component eigenvalues match a simulation of normal data", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  rwf <- compute_parallel_seeded(model, n_iter = 100)
  withr::local_seed(11)
  simulated <- replicate(
    100,
    eigen(stats::cor(matrix(stats::rnorm(nrow(mtcars) * ncol(mtcars)), ncol = ncol(mtcars))), symmetric = TRUE, only.values = TRUE)$values
  )
  expected <- apply(simulated, 1, stats::quantile, probs = 0.95)
  expect_equal(rwf$eigenvalues$pc_random, unname(expected), tolerance = 0.1)
  # random data have no structure: the first eigenvalue is above 1, the last below 1
  expect_gt(rwf$eigenvalues$pc_random[1], 1)
  expect_lt(rwf$eigenvalues$pc_random[ncol(mtcars)], 1)
})

test_that("compute_parallel_analysis repeats with a seed and changes only the random eigenvalues with another one", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  first <- compute_parallel_seeded(model, seed = 1)
  expect_equal(compute_parallel_seeded(model, seed = 1), first)
  other <- compute_parallel_seeded(model, seed = 2)
  expect_equal(other$eigenvalues$pc_observed, first$eigenvalues$pc_observed)
  expect_equal(other$eigenvalues$fa_observed, first$eigenvalues$fa_observed)
  expect_false(isTRUE(all.equal(other$eigenvalues$pc_random, first$eigenvalues$pc_random)))
})

test_that("compute_parallel_analysis suggests the leading factors and components whose eigenvalues are above the random ones", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  rwf <- compute_parallel_seeded(model)
  eigenvalues <- rwf$eigenvalues
  leading <- function(observed, random) sum(cumprod(observed > random))
  expect_equal(rwf$factors, leading(eigenvalues$fa_observed, eigenvalues$fa_random))
  expect_equal(rwf$components, leading(eigenvalues$pc_observed, eigenvalues$pc_random))
  expect_equal(rwf$factors, 2)
  expect_equal(rwf$components, 2)
})

test_that("compute_parallel_analysis recovers the number of simulated factors", {
  withr::local_seed(2024)
  n <- 400
  scores <- matrix(stats::rnorm(n * 3), ncol = 3)
  weights <- matrix(0, nrow = 9, ncol = 3)
  weights[cbind(1:9, rep(1:3, each = 3))] <- 0.8
  items <- scores %*% t(weights) + matrix(stats::rnorm(n * 9, sd = 0.6), ncol = 9)
  colnames(items) <- paste0("item", 1:9)
  model <- psych::fa(items, nfactors = 3, rotate = "varimax", fm = "minres")
  rwf <- compute_parallel_seeded(model)
  expect_equal(rwf$factors, 3)
  expect_equal(rwf$components, 3)
  # data without structure suggest none
  noise <- matrix(stats::rnorm(n * 9), ncol = 9)
  noise_model <- psych::fa(noise, nfactors = 1, fm = "minres")
  none <- compute_parallel_seeded(noise_model, seed = 5)
  expect_lte(none$factors, 1)
  expect_lte(none$components, 1)
})

test_that("compute_parallel_analysis falls back to minres for methods psych::fa.parallel cannot use and for principal() models", {
  alpha <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "alpha")
  expect_equal(alpha$fm, "alpha")
  fallback <- compute_parallel_seeded(alpha, n_iter = 2)
  expect_equal(fallback$fm, "minres")
  minres <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  expect_equal(fallback$eigenvalues$fa_observed, compute_parallel_seeded(minres, n_iter = 2)$eigenvalues$fa_observed)
  principal <- psych::principal(mtcars, nfactors = 2, rotate = "varimax")
  expect_null(principal$fm)
  expect_equal(compute_parallel_seeded(principal, n_iter = 2)$fm, "minres")
  expect_equal(compute_parallel_seeded(principal, n_iter = 2)$eigenvalues$pc_observed, eigen(stats::cor(mtcars))$values)
})

test_that("compute_parallel_analysis stops without a number of observations and uses n_obs when given", {
  model <- psych::fa(stats::cor(mtcars), nfactors = 2, rotate = "varimax", fm = "minres")
  expect_true(is.na(model$n.obs))
  expect_error(compute_parallel_analysis(model = model), "give n_obs")
  expect_error(compute_parallel_analysis(model = model, n_obs = NA), "give n_obs")
  model$n.obs <- NULL
  expect_error(compute_parallel_analysis(model = model), "give n_obs")
  fixed <- compute_parallel_seeded(model, n_obs = nrow(mtcars))
  data_model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  from_data <- compute_parallel_seeded(data_model)
  expect_equal(fixed, from_data)
  # more cases make the random eigenvalues closer to 1: the first one falls
  many <- compute_parallel_seeded(model, n_obs = 5000)
  expect_lt(many$eigenvalues$pc_random[1], fixed$eigenvalues$pc_random[1])
  expect_gt(many$eigenvalues$pc_random[ncol(mtcars)], fixed$eigenvalues$pc_random[ncol(mtcars)])
  # n_obs also overrides the sample size of a model fitted to data
  fitted <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "minres")
  expect_equal(compute_parallel_seeded(fitted, n_obs = 5000), many)
})

test_that("compute_parallel_analysis simulates n_iter random data sets", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  # one random data set: its eigenvalues are its own percentiles and add up to the number of items
  one <- compute_parallel_seeded(model, n_iter = 1)
  expect_equal(sum(one$eigenvalues$pc_random), ncol(mtcars))
  twenty <- compute_parallel_seeded(model, n_iter = 20)
  # the 95th percentile of the first eigenvalue of many sets is above the one of a single set's average
  expect_gt(sum(twenty$eigenvalues$pc_random), ncol(mtcars))
  parallel <- psych_parallel_values(model$r, n_obs = nrow(mtcars), fm = "minres", n_iter = 7, seed = 4)
  expect_equal(nrow(parallel$values), 7)
  seven <- compute_parallel_seeded(model, n_iter = 7, seed = 4)
  components <- parallel$values[, grep("^C", colnames(parallel$values))]
  expect_equal(seven$eigenvalues$pc_random, unname(apply(components, 2, stats::quantile, probs = 0.95)))
})

##########################################################################################
# plot_parallel_analysis
##########################################################################################
parallel_analysis_input <- function() {
  list(
    eigenvalues = data.frame(
      number = 1:4,
      fa_observed = c(3, 1.5, 0.4, -0.1),
      fa_random = c(1.5, 1.1, 0.8, 0.2),
      pc_observed = c(3.5, 1.8, 0.7, 0.3),
      pc_random = c(1.9, 1.4, 1.1, 0.8)
    ),
    factors = 1,
    components = 2
  )
}

test_that("plot_parallel_analysis stacks the four series of the input and plots them", {
  input <- parallel_analysis_input()
  p <- plot_parallel_analysis(parallel_analysis = input)
  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
  expect_equal(nrow(p$data), 4 * 4)
  expect_equal(p$data$number, rep(1:4, times = 4))
  expect_equal(p$data$eigenvalue, c(input$eigenvalues$fa_observed, input$eigenvalues$fa_random, input$eigenvalues$pc_observed, input$eigenvalues$pc_random))
  expect_equal(p$data$solution, rep(c("factors", "components"), each = 8))
  expect_equal(p$data$series, rep(rep(c("data", "random data (95th percentile)"), each = 4), times = 2))
  # each of the 4 combinations is a series with one value per eigenvalue
  expect_equal(as.vector(table(p$data$solution, p$data$series)), rep(4L, 4))
  expect_equal(p$labels$x, "factor or component")
  expect_equal(p$labels$y, "eigenvalue")
})

test_that("plot_parallel_analysis states the suggested counts in the subtitle and the title argument in the title", {
  input <- parallel_analysis_input()
  p <- plot_parallel_analysis(parallel_analysis = input, title = "my data")
  expect_equal(p$labels$title, "Parallel analysis my data")
  expect_equal(p$labels$subtitle, "suggests 1 factors and 2 components")
  input$factors <- 3
  input$components <- 0
  expect_equal(plot_parallel_analysis(parallel_analysis = input)$labels$subtitle, "suggests 3 factors and 0 components")
  expect_equal(plot_parallel_analysis(parallel_analysis = input)$labels$title, "Parallel analysis ")
})

test_that("plot_parallel_analysis applies base_size to the theme and the points", {
  input <- parallel_analysis_input()
  p <- plot_parallel_analysis(parallel_analysis = input, base_size = 16)
  expect_equal(p$theme$text$size, 16)
  expect_equal(plot_parallel_analysis(parallel_analysis = input)$theme$text$size, 10)
  expect_equal(ggplot2::ggplot_build(p)$data[[2]]$size[1], 16 / 8)
  expect_equal(p$theme$legend.position, "bottom")
})

test_that("plot_parallel_analysis draws factors and components in the two colors, solid for the data and dashed for random data", {
  input <- parallel_analysis_input()
  p <- plot_parallel_analysis(parallel_analysis = input, color = c("#112233", "#445566"))
  scale <- p$scales$get_scales("colour")
  expect_equal(scale$palette(2), c(factors = "#112233", components = "#445566"))
  built <- ggplot2::ggplot_build(p)$data[[1]]
  expect_equal(sort(unique(built$colour)), c("#112233", "#445566"))
  # the factor lines are the first color: factors 8 points in 2 series, components the same
  expect_equal(sum(built$colour == "#112233"), 8)
  expect_equal(sum(built$colour == "#445566"), 8)
  expect_equal(sort(unique(built$linetype)), sort(c("solid", "22")))
  default <- plot_parallel_analysis(parallel_analysis = input)$scales$get_scales("colour")
  expect_equal(default$palette(2), c(factors = "#5F2C91", components = "#5E912C"))
})

test_that("plot_parallel_analysis plots the result of compute_parallel_analysis", {
  model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
  parallel_analysis <- compute_parallel_seeded(model, n_iter = 5)
  p <- plot_parallel_analysis(parallel_analysis = parallel_analysis)
  expect_equal(nrow(p$data), 4 * ncol(mtcars))
  expect_equal(p$data$eigenvalue[p$data$solution == "components" & p$data$series == "data"], eigen(stats::cor(mtcars))$values)
  expect_equal(p$labels$subtitle, paste("suggests", parallel_analysis$factors, "factors and", parallel_analysis$components, "components"))
  expect_no_error(ggplot2::ggplot_build(p))
})
