##########################################################################################
# helpers local to this file
##########################################################################################
# Sends the plots these functions print to a throw-away graphics device
local_null_device_anova_plot <- function(env = parent.frame()) {
  grDevices::pdf(NULL)
  device <- grDevices::dev.cur()
  withr::defer(if (device %in% grDevices::dev.list()) grDevices::dev.off(device), envir = env)
}

# Group summaries computed with base R, in the form Rmisc::summarySE returns them
reference_summary <- function(df, dv, groups) {
  df <- df[stats::complete.cases(df[, c(groups, dv)]), ]
  cells <- split(df[[dv]], df[groups], drop = TRUE)
  out <- data.frame(N = sapply(cells, length), mean = sapply(cells, mean), sd = sapply(cells, stats::sd))
  out$se <- out$sd / sqrt(out$N)
  out$ci <- stats::qt(0.975, out$N - 1) * out$se
  out
}

# Reads the text and font size of one title-like grob of the ggplot inside the grob that
# plot_oneway() and plot_interaction() wrap their plots in (as_ggplot of arrangeGrob)
panel_text_anova_plot <- function(plot, name) {
  gtable <- plot$layers[[1]]$geom_params$grob$children[[1]]$grobs[[1]]
  text <- gtable$grobs[[which(gtable$layout$name == name)]]$children[[1]]
  list(label = text$label, size = as.numeric(text$gp$fontsize))
}

##########################################################################################
# plot_oneway
##########################################################################################
test_that("plot_oneway group summaries match base R means, sds, standard errors and t intervals", {
  local_null_device_anova_plot()
  rwf <- quietly(plot_oneway(df = mtcars, dv = c(1, 3), iv = c(2, 9)))
  expect_named(rwf, c("plot_data", "plot_data_df", "plots"))
  expect_named(rwf$plot_data, c("cyl_mpg", "am_mpg", "cyl_disp", "am_disp"))
  expect_named(rwf$plots, names(rwf$plot_data))

  for (combination in list(c("cyl", "mpg"), c("am", "mpg"), c("cyl", "disp"), c("am", "disp"))) {
    summary_table <- rwf$plot_data[[paste(combination, collapse = "_")]]
    reference <- reference_summary(mtcars, combination[2], combination[1])
    expect_equal(as.character(summary_table[[combination[1]]]), rownames(reference))
    expect_equal(summary_table$N, unname(reference$N))
    expect_equal(summary_table[[combination[2]]], unname(reference$mean))
    expect_equal(summary_table$sd, unname(reference$sd))
    expect_equal(summary_table$se, unname(reference$se))
    expect_equal(summary_table$ci, unname(reference$ci))
  }
  expect_equal(names(rwf$plot_data_df), c("cyl", "am", "mpg", "disp", "N", "sd", "se", "ci"))
  expect_equal(nrow(rwf$plot_data_df), 3 + 2 + 3 + 2)
})

test_that("plot_oneway returns buildable ggplots for every error-bar type", {
  local_null_device_anova_plot()
  for (type in c("se", "ci", "sd", "")) {
    for (order_factor in c(TRUE, FALSE)) {
      rwf <- quietly(plot_oneway(df = mtcars, dv = 1, iv = 2, type = type, order_factor = order_factor, title = "t", note = "n"))
      expect_s3_class(rwf$plots$cyl_mpg, "ggplot")
      expect_no_error(ggplot2::ggplot_build(rwf$plots$cyl_mpg))
    }
  }
})

test_that("plot_oneway drops missing values and skips IVs with a single level", {
  local_null_device_anova_plot()
  df <- mtcars
  df$mpg[1:3] <- NA
  df$constant <- "a"
  rwf <- quietly(plot_oneway(df = df, dv = 1, iv = c(2, 12)))
  reference <- reference_summary(df, "mpg", "cyl")
  expect_equal(rwf$plot_data$cyl_mpg$N, unname(reference$N))
  expect_equal(rwf$plot_data$cyl_mpg$mpg, unname(reference$mean))
  expect_null(rwf$plot_data$constant_mpg)
  expect_null(rwf$plots$constant_mpg)
  expect_equal(sum(rwf$plot_data_df$N), sum(!is.na(df$mpg)))
})

test_that("plot_oneway applies base_size, title, note and width to the panel text", {
  local_null_device_anova_plot()
  df <- mtcars
  names(df)[9] <- "transmission_group_variable_label"
  rwf <- quietly(plot_oneway(df = df, dv = 1, iv = 9, base_size = 14, type = "ci", title = "My title", note = "My note", width = 10))
  plot <- rwf$plots[[1]]
  # theme_bw(base_size): plot title 1.2 x, caption 0.8 x, axis titles 1 x base_size
  expect_equal(panel_text_anova_plot(plot, "title"), list(label = "My title", size = 14 * 1.2))
  expect_equal(panel_text_anova_plot(plot, "caption"), list(label = "Bars are 95% confidence intervals of the mean My note", size = 14 * 0.8))
  expect_equal(panel_text_anova_plot(plot, "ylab-l")$size, 14)
  # the axis title of the IV is wrapped at width characters
  expect_equal(panel_text_anova_plot(plot, "ylab-l")$label, "Transmission\ngroup\nvariable\nlabel")
  wide <- quietly(plot_oneway(df = df, dv = 1, iv = 9, width = 60))
  expect_equal(panel_text_anova_plot(wide$plots[[1]], "ylab-l")$label, "Transmission group variable label")
  expect_equal(panel_text_anova_plot(wide$plots[[1]], "ylab-l")$size, 20)
})

test_that("plot_oneway caption names the error-bar type", {
  local_null_device_anova_plot()
  captions <- c(se = "Bars are standard errors n", ci = "Bars are 95% confidence intervals of the mean n", sd = "Bars are standard deviations n")
  for (type in names(captions)) {
    rwf <- quietly(plot_oneway(df = mtcars, dv = 1, iv = 2, type = type, note = "n"))
    expect_equal(panel_text_anova_plot(rwf$plots[[1]], "caption")$label, captions[[type]])
  }
  rwf <- quietly(plot_oneway(df = mtcars, dv = 1, iv = 2, type = "", note = "n"))
  expect_equal(panel_text_anova_plot(rwf$plots[[1]], "caption")$label, "n")
})

test_that("plot_oneway parallel branch gives the same summaries as the sequential branch (slow: starts a worker)", {
  local_null_device_anova_plot()
  withr::defer(future::plan(future::sequential))
  df <- mtcars[, c(2, 8, 9, 10, 11, 1, 3, 4)]
  # one core: more than 4 IV-DV combinations switch to future.apply
  testthat::local_mocked_bindings(detectCores = function(...) 1L, .package = "parallel")
  messages <- character()
  parallel_result <- quietly(withCallingHandlers(
    plot_oneway(df = df, dv = 6:8, iv = 1:5),
    message = function(m) messages <<- c(messages, conditionMessage(m))
  ))
  expect_true(any(grepl("Parallel processing with 1 workers for 15 plots", messages, fixed = TRUE)))
  expect_true(inherits(future::plan(), "sequential"))
  testthat::local_mocked_bindings(detectCores = function(...) 1000L, .package = "parallel")
  sequential_result <- quietly(plot_oneway(df = df, dv = 6:8, iv = 1:5))
  expect_equal(parallel_result$plot_data, sequential_result$plot_data)
  expect_equal(parallel_result$plot_data_df, sequential_result$plot_data_df)
  expect_named(parallel_result$plots, names(sequential_result$plots))
  # the plots built in the worker carry the same caption as the sequential ones
  expect_equal(panel_text_anova_plot(parallel_result$plots[[1]], "caption")$label, "Bars are standard errors ")
  expect_equal(panel_text_anova_plot(parallel_result$plots[[1]], "caption"), panel_text_anova_plot(sequential_result$plots[[1]], "caption"))
  expect_equal(parallel_result$plot_data$cyl_mpg$mpg, unname(reference_summary(mtcars, "mpg", "cyl")$mean))
})

##########################################################################################
# plot_interaction
##########################################################################################
test_that("plot_interaction cell summaries match base R", {
  local_null_device_anova_plot()
  rwf <- quietly(plot_interaction(df = mtcars, dv = 1, iv = c(2, 9)))
  expect_named(rwf, c("plot_data", "plot_data_df", "plots"))
  expect_named(rwf$plot_data, c("am_cyl_mpg", "cyl_am_mpg"))
  summary_table <- rwf$plot_data$am_cyl_mpg
  reference <- reference_summary(mtcars, "mpg", c("am", "cyl"))
  reference <- reference[order(rownames(reference)), ]
  summary_table <- summary_table[order(paste(summary_table$am, summary_table$cyl, sep = ".")), ]
  expect_equal(summary_table$N, unname(reference$N))
  expect_equal(summary_table$mpg, unname(reference$mean))
  expect_equal(summary_table$sd, unname(reference$sd))
  expect_equal(summary_table$se, unname(reference$se))
  expect_equal(summary_table$ci, unname(reference$ci))
  expect_equal(names(rwf$plot_data_df), c("cyl", "am", "mpg", "N", "sd", "se", "ci"))
})

test_that("plot_interaction builds one plot per ordered IV pair and DV", {
  local_null_device_anova_plot()
  rwf <- quietly(plot_interaction(df = mtcars, dv = c(1, 3), iv = c(2, 9, 10), type = "ci"))
  expect_length(rwf$plots, 3 * 2 * 2)
  expect_true(all(c("am_cyl_mpg", "cyl_am_mpg", "gear_am_disp") %in% names(rwf$plots)))
  for (type in c("se", "sd", "")) {
    for (order_factor in c(TRUE, FALSE)) {
      single <- quietly(plot_interaction(df = mtcars, dv = 1, iv = c(9, 10), type = type, order_factor = order_factor))
      for (p in single$plots) {
        expect_s3_class(p, "ggplot")
        expect_no_error(ggplot2::ggplot_build(p))
      }
    }
  }
})

test_that("plot_interaction drops incomplete rows", {
  local_null_device_anova_plot()
  df <- mtcars
  df$mpg[c(1, 3)] <- NA
  df$am[5] <- NA
  rwf <- quietly(plot_interaction(df = df, dv = 1, iv = c(2, 9)))
  expect_equal(sum(rwf$plot_data$am_cyl_mpg$N), sum(stats::complete.cases(df[, c("mpg", "cyl", "am")])))
})

test_that("plot_interaction applies base_size, title and note to the panel text", {
  local_null_device_anova_plot()
  rwf <- quietly(plot_interaction(df = mtcars, dv = 1, iv = c(2, 9), base_size = 12, type = "sd", title = "My title", note = "My note"))
  for (plot in rwf$plots) {
    expect_equal(panel_text_anova_plot(plot, "title"), list(label = "My title", size = 12 * 1.2))
    expect_equal(panel_text_anova_plot(plot, "caption"), list(label = "Bars are standard deviations My note", size = 12 * 0.8))
    expect_equal(panel_text_anova_plot(plot, "ylab-l")$size, 12)
  }
  default <- quietly(plot_interaction(df = mtcars, dv = 1, iv = c(2, 9)))
  expect_equal(panel_text_anova_plot(default$plots[[1]], "title"), list(label = "", size = 20 * 1.2))
  expect_equal(panel_text_anova_plot(default$plots[[1]], "caption")$label, "Bars are standard errors ")
})

test_that("plot_interaction parallel branch gives the same summaries as the sequential branch (slow: starts a worker)", {
  local_null_device_anova_plot()
  withr::defer(future::plan(future::sequential))
  testthat::local_mocked_bindings(detectCores = function(...) 1L, .package = "parallel")
  messages <- character()
  parallel_result <- quietly(withCallingHandlers(
    plot_interaction(df = mtcars, dv = 1, iv = c(2, 8, 9, 10)),
    message = function(m) messages <<- c(messages, conditionMessage(m))
  ))
  expect_true(any(grepl("Parallel processing with 1 workers for 12 plots", messages, fixed = TRUE)))
  expect_true(inherits(future::plan(), "sequential"))
  testthat::local_mocked_bindings(detectCores = function(...) 1000L, .package = "parallel")
  sequential_result <- quietly(plot_interaction(df = mtcars, dv = 1, iv = c(2, 8, 9, 10)))
  expect_length(parallel_result$plots, 12)
  expect_equal(parallel_result$plot_data, sequential_result$plot_data)
  expect_equal(parallel_result$plot_data_df, sequential_result$plot_data_df)
  expect_named(parallel_result$plots, names(sequential_result$plots))
  # N of a cell is a hand count
  expect_equal(sum(parallel_result$plot_data$am_cyl_mpg$N), nrow(mtcars))
  expect_equal(parallel_result$plot_data$am_cyl_mpg$N[parallel_result$plot_data$am_cyl_mpg$am == 1 & parallel_result$plot_data$am_cyl_mpg$cyl == 4], sum(mtcars$am == 1 & mtcars$cyl == 4))
})

##########################################################################################
# plot_oneway_diagnostics
##########################################################################################
test_that("plot_oneway_diagnostics returns a diagnostic plot per IV-DV pair built from lm()", {
  local_null_device_anova_plot()
  rwf <- quietly(plot_oneway_diagnostics(df = mtcars, dv = 1:2, iv = 9:10))
  expect_type(rwf, "list")
  expect_named(rwf, c("am_mpg", "gear_mpg", "am_cyl", "gear_cyl"))
  expect_s4_class(rwf$am_mpg, "ggmultiplot")
  expect_length(rwf$am_mpg@plots, 6)
  for (p in rwf$am_mpg@plots) {
    expect_s3_class(p, "ggplot")
    expect_no_error(quietly(ggplot2::ggplot_build(p)))
  }
  model <- stats::lm(mpg ~ factor(am), data = mtcars)
  residual_data <- rwf$am_mpg@plots[[1]]$data
  expect_equal(residual_data$.resid, unname(stats::residuals(model)))
  expect_equal(residual_data$.fitted, unname(stats::fitted(model)))
})

test_that("plot_oneway_diagnostics drops singleton groups and missing values", {
  local_null_device_anova_plot()
  df <- mtcars
  df$mpg[c(1, 2)] <- NA
  # carb has two levels with a single observation (6 and 8)
  rwf <- quietly(plot_oneway_diagnostics(df = df, dv = 1, iv = 11))
  kept <- df[!is.na(df$mpg) & !df$carb %in% c(6, 8), ]
  model <- stats::lm(mpg ~ factor(carb), data = kept)
  residual_data <- rwf$carb_mpg@plots[[1]]$data
  expect_equal(nrow(residual_data), nrow(kept))
  expect_equal(residual_data$.resid, unname(stats::residuals(model)))
})

test_that("plot_oneway_diagnostics applies base_size to every panel theme", {
  local_null_device_anova_plot()
  rwf <- quietly(plot_oneway_diagnostics(df = mtcars, dv = 1, iv = 9, base_size = 14))
  for (p in rwf$am_mpg@plots) {
    expect_equal(p$theme$text$size, 14)
  }
  default <- quietly(plot_oneway_diagnostics(df = mtcars, dv = 1, iv = 9))
  expect_equal(default$am_mpg@plots[[1]]$theme$text$size, 10)
})

test_that("plot_oneway_diagnostics parallel branch gives the same models as the sequential branch (slow: starts a worker)", {
  local_null_device_anova_plot()
  withr::defer(future::plan(future::sequential))
  df <- mtcars[, c(2, 8, 9, 10, 11, 1)]
  testthat::local_mocked_bindings(detectCores = function(...) 1L, .package = "parallel")
  messages <- character()
  parallel_result <- quietly(withCallingHandlers(
    plot_oneway_diagnostics(df = df, dv = 6, iv = 1:5),
    message = function(m) messages <<- c(messages, conditionMessage(m))
  ))
  expect_true(any(grepl("Parallel processing with 1 workers for 5 plots", messages, fixed = TRUE)))
  expect_true(inherits(future::plan(), "sequential"))
  expect_named(parallel_result, c("cyl_mpg", "vs_mpg", "am_mpg", "gear_mpg", "carb_mpg"))
  model <- stats::lm(mpg ~ factor(am), data = mtcars)
  residual_data <- parallel_result$am_mpg@plots[[1]]$data
  expect_equal(residual_data$.resid, unname(stats::residuals(model)))
  expect_equal(residual_data$.fitted, unname(stats::fitted(model)))
})
