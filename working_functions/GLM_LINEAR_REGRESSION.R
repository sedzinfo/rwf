##########################################################################################
# SCATTERPLOT
##########################################################################################
#' @title Scatter plots for all variable pairs in a data frame
#' @description Generates a scatter plot with a smoothing line and marginal
#'   histograms for every pair of numeric columns in \code{df}. Each plot
#'   includes Pearson r, explained variance, the regression equation, and the
#'   regression angle in its caption (when the default \code{y ~ x} formula is
#'   used).
#'
#'   When the number of pairs exceeds four times the available CPU cores the
#'   plots are produced in parallel via \code{future.apply}, otherwise
#'   sequentially.
#'
#' @param df A data frame of numeric variables. When \code{df} has exactly two
#'   columns the first is treated as the predictor and the second as the
#'   outcome.
#' @param method Smoothing method passed to \code{geom_smooth}. It accepts
#'   \code{"lm"}, \code{"glm"}, \code{"gam"}, \code{"loess"}, or a function
#'   such as \code{MASS::rlm}. Default \code{lm}.
#' @param formula Formula passed to \code{geom_smooth}. Default \code{y ~ x}.
#'   When a non-default formula is supplied the caption shows only pairwise n.
#' @param base_size Base font size in pt passed to \code{theme_bw}. Default
#'   \code{10}.
#' @param coord_equal Logical. If \code{TRUE} both axes share the same scale
#'   and limits. Default \code{FALSE}.
#' @param all_orders Logical. If \code{TRUE} both (X, Y) and (Y, X) orderings
#'   are plotted for each pair. Default \code{FALSE}.
#' @param title Character. Plot title applied to every panel. Default \code{""}.
#' @param combinations A two-column data frame specifying which pairs to plot.
#'   Column 1 is the x-variable name, column 2 is the y-variable name. When
#'   \code{NULL} (default) all pairs are derived automatically from \code{df}.
#' @param str_aes Logical. If \code{TRUE} variable names are passed through
#'   \code{str_aes()} to clean axis labels. Default \code{TRUE}.
#'
#' @return A named list of ggplot objects, one per variable pair. Names follow
#'   the pattern \code{"x_y"}.
#'
#' @import ggplot2
#' @importFrom future plan multisession sequential
#' @importFrom future.apply future_lapply
#' @importFrom parallel detectCores
#' @importFrom ggpubr as_ggplot
#' @importFrom ggExtra ggMarginal
#' @importFrom grDevices pdf
#' @keywords regression
#' @export
#' @examples
#' result <- plot_scatterplot(
#'   df = mtcars,
#'   title = "",
#'   coord_equal = TRUE,
#'   base_size = 10
#' )
#' plot_multiplot(plotlist = result[1:12], cols = 4)
#'
#' # Two-column data frame: first column = predictor, second = outcome
#' plot_scatterplot(
#'   df = mtcars[, 1:2], base_size = 10, coord_equal = TRUE,
#'   all_orders = FALSE
#' )
#'
#' # Custom variable pairs
#' plot_scatterplot(
#'   df = mtcars, base_size = 10, coord_equal = TRUE,
#'   combinations = data.frame(
#'     x = c("mpg", "mpg", "mpg"),
#'     y = c("cyl", "hp", "disp")
#'   )
#' )
#'
#' # Simulated near-perfect correlation
#' x <- rnorm(1000)
#' y <- x + rnorm(x, sd = .1)
#' plot_scatterplot(
#'   df = data.frame(x, y),
#'   title = "Random Simulation",
#'   coord_equal = TRUE
#' )
plot_scatterplot <- function(df, method = lm, formula = y ~ x, base_size = 10, coord_equal = FALSE, all_orders = FALSE, title = "", combinations = NULL, str_aes = TRUE) {
  output_plot <- function(i) {
    tempdata <- data.frame(df[, combinations[i, 1]], df[, combinations[i, 2]])
    names(tempdata) <- c(combinations[i, 1], combinations[i, 2])
    tempdata <- tempdata[complete.cases(tempdata), ]
    if (nrow(tempdata) >= 2) {
      if (str_aes) {
        names(tempdata) <- str_aes(names(tempdata))
      }
      pearsonr <- stats::cor(tempdata[, 1], tempdata[, 2], use = "pairwise")
      model <- lm(tempdata[, 2] ~ tempdata[, 1])
      model_coef <- coef(model)
      slope <- model_coef[[2]]
      degrees <- rad2deg(atan(slope))
      if (degrees > 180) {
        degrees <- 360 - degrees
      }
      if (as.character(toString(formula)) == "~, y, x") {
        note <- paste0(
          "Pairwise n = ", nrow(tempdata[complete.cases(tempdata), ]),
          "\nPearson r = ", round(pearsonr, 4),
          "\nExplained Variance = ", round(pearsonr^2, 4) * 100, "%",
          "\ny = ", round(model_coef[[2]], 4),
          "x + ", round(model_coef[[1]], 4),
          "\nAngle = ", round(degrees, 2), " (degrees, in data units)"
        )
      } else {
        note <- paste0("Pairwise n = ", nrow(tempdata[complete.cases(tempdata), ]))
      }
      scatter <- ggplot(tempdata, aes(x = tempdata[, 1], y = tempdata[, 2])) +
        geom_count(alpha = .1) +
        geom_smooth(method = method, se = TRUE, na.rm = TRUE, formula = formula) +
        labs(x = names(tempdata)[1], y = names(tempdata)[2], title = title, caption = note) +
        geom_rug(size = 0.1, alpha = .1) +
        theme_bw(base_size = base_size) +
        theme(
          legend.position = "left",
          legend.justification = c(0, 1),
          legend.margin = margin(t = -10, r = 0, b = 0, l = 0, unit = "pt")
        )
      if (min(tempdata[, 1], na.rm = TRUE) <= 0 & max(tempdata[, 1], na.rm = TRUE) >= 0) {
        scatter <- scatter + geom_vline(xintercept = 0, alpha = .5, color = "gray25")
      }
      if (min(tempdata[, 1], na.rm = TRUE) <= 0 & max(tempdata[, 1], na.rm = TRUE) >= 0) {
        scatter <- scatter + geom_hline(yintercept = 0, alpha = .5, color = "gray25")
      }
      if (coord_equal) {
        maximum_xy <- max(c(tempdata[, 1], tempdata[, 2]))
        minimum_xy <- min(c(tempdata[, 1], tempdata[, 2]))
        scatter <- scatter + coord_equal() +
          scale_x_continuous(limits = c(minimum_xy, maximum_xy)) +
          scale_y_continuous(limits = c(minimum_xy, maximum_xy))
      }
      ggpubr::as_ggplot(ggExtra::ggMarginal(scatter, type = "histogram", fill = "gray25", color = "gray50"))
    }
  }

  if (is.null(combinations)) {
    combinations <- comparison_combinations(df, all_orders = all_orders)
    names(combinations) <- c("x", "y")
  }
  combinations <- change_data_type(combinations, type = "character")
  combinations <- combinations[!combinations[, 1] == combinations[, 2], ]
  row.names(combinations) <- paste0(combinations[, 1], "_", combinations[, 2])

  n_rows <- nrow(combinations)
  n_cores <- parallel::detectCores()
  use_parallel <- n_cores * 4 < n_rows

  if (use_parallel) {
    message("Parallel processing with ", n_cores, " workers for ", n_rows, " plots")
    future::plan(future::multisession, workers = n_cores)
    scatterplots <- setNames(
      future.apply::future_lapply(seq_len(n_rows), function(i) {
        pdf(NULL)
        output_plot(i)
      }, future.seed = TRUE),
      row.names(combinations)
    )
    future::plan(future::sequential)
    gc(full = TRUE)
  } else {
    scatterplots <- setNames(
      lapply(seq_len(n_rows), output_plot),
      row.names(combinations)
    )
  }
  return(scatterplots)
}
##########################################################################################
# REGRESSION
##########################################################################################
#' @title Regression
#' @description Reports a linear model from \code{lm}: fit, coefficients, ANOVA, outliers, the Durbin-Watson test, VIF and case diagnostics, printed and written to text, PDF and Excel files when \code{file} is given.
#' @param model object ml
#' @param base_size base font size
#' @param title plot title
#' @param w width of pdf file. Relevant only when file string is not empty
#' @param h height of pdf file. Relevant only when file string is not empty
#' @param plot_diagnostics if TRUE it will output linear model diagnostics plots
#' @param file output filename
#' @return list with \code{r}, \code{coefficients}, \code{anova}, \code{deviance}, \code{variance_covariance}, \code{outlier_test}, \code{durbin_watson}, \code{vif}, \code{call} and \code{diagnostics} (the residuals and influence measures of each case)
#' @note
#' \enumerate{
#' \item Standardized residuals beyond +-1.96 are highlighted, but in a correct model about 5\% of cases lie there, so they are a concern only when many more do; values beyond +-3.29 are outliers (Field et al., 2012) \cr
#' \strong{Standardized residuals} are residuals divided by an estimated standard deviation and they can be interpreted as z scores in that:
#' \itemize{
#'   \item 95.00\% of z-scores lie between -1.96 and +1.96
#'   \item 99.00\% of z-scores lie between -2.58 and +2.58
#'   \item 99.90\% of z-scores lie between -3.29 and +3.29
#'   }
#' \item \strong{Studentized residuals}: indicate the ability of the model to predict that case. They follow a t distribution.
#' \item \strong{DFFITS}: indicate the difference between the adjusted predicted value and the original predicted value, in standard errors.
#' Adjusted predicted value for a case refers to the predicted value of that case, when that case is excluded from model fit.
#' \item \strong{Cook's distance}: measures the influence of a case on the model as a whole: its residual and leverage combined. Values > 1 are a concern (Cook and Weisberg, 1982).
#' \item \strong{Hat values}: indicate leverage. Problematic values for Hat values 2 or 3 times the average p/n.
#' The average leverage value is p/n, p=number of coefficients (the intercept included), n=number of participants.
#' With an intercept, leverage values lie between 1/n (no influence) and 1 (complete influence over prediction).
#' \itemize{
#'   \item Hoaglin and Welsch (1978) recommend investigating cases with values greater than twice the average (2p/n)
#'   \item Stevens (2002) recommends investigating cases with values greater than three times the average (3p/n)
#'   }
#' }
#' \strong{T-tests}: test the hypothesis that b's are different from 0 \cr
#' \strong{Multiple R^2}: Variance Explained \cr
#' \strong{Adjusted R^2}: Indicates how much variance in Y would be accounted for if the model is derived from the population from which the sample was taken.
#' Ideally, R^2 = Adjusted R^2 \cr
#' \strong{F-Statistic}: tests the null hypothesis that the overall model has no effect \cr
#' \strong{Covariance ratios}: critical values CVR>1+[3(k+1)/n] or CVR<1-[3(k+1)/n]. In general we should obtain small values or we may have to remove cases \cr\cr\cr
#' \strong{ASSUMPTIONS}
#' \enumerate{
#'   \item variable types: All predictors must be quantitative or categorical (with two levels),
#'         and the outcome variable must be quantitative (interval data),
#'         continuous and unbounded (no constraints on the variability of the outcome)
#'   \item Non-zero variance
#'   \item No perfect multicollinearity
#'   \item Predictors are uncorrelated with "external variables"
#'   \item Homoscedasticity: At each level of the predictor variable(s), the variance of the residual terms should be constant.
#'         Residuals at each level of the predictor(s) should have similar variance (homoscedasticity)
#'   \item Independent errors: For any two observations the residual terms should be uncorrelated (or independent)\cr
#'         This eventuality is sometimes described as a lack of autocorrelation.
#'         This assumption can be tested with the Durbin-Watson test, which tests for serial correlations between errors.
#'         Specifically, it tests whether adjacent residuals are correlated.
#'         The size of the Durbin-Watson statistic depends upon the number of predictors in the model and the number of observations.
#'         As a very conservative rule of thumb, values less than 1 or greater than 3 are definitely cause for concern;
#'         however, values closer to 2 may still be problematic depending on your sample and model.
#'         R also provides a p-value of the autocorrelation.
#'         Be very careful with the Durbin-Watson test, though, as it depends on the order of the data: if you reorder your data, you'll get a different value.
#'   \item Normally distributed errors: It is assumed that the residuals in the model are random, normally distributed variables with a mean of 0
#'   \item Independence: It is assumed that all of the values of the outcome variable are independent
#'         (in other words, each value of the outcome variable comes from a separate entity)
#'   \item Linearity: The mean values of the outcome variable for each increment of the predictor(s) lie along a straight line
#' }
#' @import ggfortify
#' @importFrom stats confint deviance
#' @importFrom car vif
#' @keywords regression
#' @export
#' @examples
#' form <- formula(mpg ~ qsec)
#' regressionmodel <- lm(form, data = mtcars)
#' multipleregressionmodel <- lm(mpg ~ qsec * hp * wt * drat, data = mtcars)
#' res <- report_regression(model = regressionmodel, plot_diagnostics = TRUE)
#' res <- report_regression(model = multipleregressionmodel)
#' res <- report_regression(
#'   model = regressionmodel,
#'   file = file.path(tempdir(), "regression")
#' )
#' res <- report_regression(
#'   model = multipleregressionmodel,
#'   file = file.path(tempdir(), "regression"),
#'   plot_diagnostics = TRUE
#' )
report_regression <- function(model, base_size = 10, title = "", file = NULL, w = 10, h = 10, plot_diagnostics = TRUE) {
  anova <- NULL
  instruction_coefficients <- c(
    "Unstandardized coefficients (b's) indicate the change in the outcome resulting from a unit change in the predictor",
    "Standardized coefficients (for more than one predictor): the change in the outcome, in standard deviations of the outcome, for a change of one standard deviation in the predictor",
    "t-test checks if coefficients are significantly different from 0. Coefficients of 0 indicate no predictor effects",
    "Significance value for t-test"
  )
  instruction_anova <- c(
    "Sequential (type I) F test of each term: the variance it explains beyond the terms listed before it, so the order of the terms matters. A significant F shows that the term adds to the prediction. The F test of the whole model is in summary(model)",
    "Significance value for the F test of the term",
    "Null hypothesis: the term explains no variance beyond the terms before it"
  )
  instruction_durbin <- c(
    "Test the assumption of independent errors.\nTest values may vary between 0 and 4.\nValues above 3 and below 1 are problematic.\nValues of 2 are ideal indicating uncorrelated residuals.
                        \nA value greater than 2 indicates a negative correlation between adjacent residuals.\nA value less than 2 indicates a positive correlation between adjacent residuals.",
    "Autocorrelation",
    "Durbin-Watson Statistic",
    "Significance value for Durbin-Watson Statistic, from 1000 bootstrap samples (car::durbinWatsonTest), so it changes a little from run to run"
  )
  instruction_vif <- c(
    "Variance Inflation Factor VIF indicates whether a predictor has strong linear relationship with other predictors. If the largest VIF is greater than 10 it is problematic Myers(1990).",
    "Tolerance=1/VIF. Tolerance below .1 indicates a serious problem, below .2 a potential problem (Menard, 1995).",
    "Mean VIF: if the average VIF is substantially greater than 1, the regression may be biased (Bowerman & O'Connell, 1990)."
  )
  if (plot_diagnostics) {
    plot <- autoplot(model, which = 1:6, ncol = 2) +
      labs(
        title = title,
        caption = paste0(deparse(model$terms), "\nobservations=", nrow(model$model))
      ) +
      theme_bw(base_size = base_size) +
      theme(axis.text.x = element_text(angle = 20, hjust = 1))
    report_pdf(plot, file = file, title = title, w = w, h = h, print_plot = TRUE)
  }

  outlier_test <- car::outlierTest(model)
  dw <- car::durbinWatsonTest(model)
  vif <- data.frame()
  try(
    {
      vif_result <- car::vif(model, type = "predictor")
      vif <- data.frame(
        vif = vif_result,
        tolerance = 1 / vif_result,
        mean_vif = mean(vif_result),
        check.names = FALSE
      )
    },
    silent = TRUE
  )
  diagnostics <- data.frame(
    simple_residuals = stats::resid(model),
    standard_residuals = stats::rstandard(model),
    student_residuals = stats::rstudent(model),
    fitted = stats::fitted(model),
    cooks_distance = stats::cooks.distance(model),
    dffits = stats::dffits(model),
    hatvalues = stats::hatvalues(model),
    covariance_ratio = data.frame(covariance_ratio = stats::covratio(model)),
    dfbeta = stats::dfbeta(model),
    effects = model$effects,
    check.names = FALSE
  )
  # standardized coefficients: b * sd(x) / sd(y), with the sd of the coefficient's own column
  # of the model matrix, so that factor levels and interaction terms are standardized too
  b <- summary(model)$coefficients[, "Estimate"]
  b <- b[names(b) != "(Intercept)"]
  x <- stats::model.matrix(model)[, names(b), drop = FALSE]
  standardized <- b * apply(x, 2, stats::sd) / stats::sd(stats::model.response(stats::model.frame(model)))
  model_coefficients <- Reduce(
    function(x, y) merge(x, y, all = TRUE, sort = FALSE, by = "row.names"),
    list(
      data.frame(standardized = standardized, check.names = FALSE),
      data.frame(summary(model)[[4]], stats::confint(model), check.names = FALSE)
    )
  )
  result <- list(
    r = data.frame(r_squared = summary(model)$r.squared, adjusted_r_squared = summary(model)$adj.r.squared),
    coefficients = model_coefficients,
    anova = anova(model),
    deviance = data.frame(deviance = stats::deviance(model)),
    variance_covariance = data.frame(stats::vcov(model), check.names = FALSE),
    outlier_test = data.frame(
      rstudent = outlier_test$rstudent,
      p = outlier_test$p,
      bonf.p = outlier_test$bonf.p,
      signif = outlier_test$signif,
      cutoff = outlier_test$cutoff
    ),
    durbin_watson = data.frame(
      dw$r,
      dw$dw,
      dw$p,
      dw$alternative
    ),
    vif = vif,
    # formula(model), not eval(model$call$formula): a formula kept in a variable (lm(form, ...))
    # is then found wherever the model was made, not only in the global environment
    call = data.frame(call = paste0("lm(", deparse(formula(model)), ",data=", model$call$data, ")")),
    diagnostics = diagnostics
  )

  write_txt(
    {
      output_separator("Summary", output = summary(model))
      output_separator("Coefficients", output = result$coefficients, instruction = instruction_coefficients)
      output_separator("ANOVA", output = result$anova, instruction = instruction_anova)
      output_separator("Deviance", output = result$deviance)
      output_separator("Outliers", output = result$outlier_test)
      output_separator("Durbin Watson", output = result$durbin_watson, instruction = instruction_durbin)
      if (nrow(vif) > 0) {
        output_separator("MULTICOLLINEARITY", output = result$vif, instruction = instruction_vif)
      }
      output_separator("CALL", output = result$call)
    },
    file = file
  )
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(result$r, workbook = wb, sheet = "r")
    excel_critical_value(result$coefficients,
      workbook = wb, sheet = "Coefficients", title = NULL,
      comment = list(
        Estimate = instruction_coefficients[1],
        standardized = instruction_coefficients[2],
        "t value" = instruction_coefficients[3],
        "Pr(>|t|)" = instruction_coefficients[4],
        "Std. Error" = "Standard Error of Estimates",
        "2.5 %" = "Lower bound of the 95% confidence interval of the unstandardized Estimate",
        "97.5 %" = "Upper bound of the 95% confidence interval of the unstandardized Estimate"
      ),
      critical = list("Pr(>|t|)" = "<0.05"),
      numFmt = "#0.00"
    )
    excel_critical_value(result$anova,
      workbook = wb, sheet = "ANOVA",
      title = instruction_anova[3],
      comment = list(
        "F value" = instruction_anova[1],
        "Pr(>F)" = instruction_anova[2]
      ),
      critical = list("Pr(>F)" = "<0.05"),
      numFmt = "#0.00"
    )
    # excel_critical_value(deviance,workbook=wb,sheet="Deviance",title="fit index",numFmt="#0.00")
    excel_critical_value(result$variance_covariance, workbook = wb, sheet = "Variance Covariance", numFmt = "#0.00")
    excel_critical_value(result$outlier_test, workbook = wb, sheet = "Outliers", numFmt = "#0.00")
    excel_critical_value(result$durbin_watson,
      workbook = wb, sheet = "Durbin Watson", title = toString(instruction_durbin[1]),
      comment = list(
        dw.r = instruction_durbin[2],
        dw.dw = instruction_durbin[3],
        dw.p = instruction_durbin[4],
        dw.alternative = "Alternative hypothesis"
      ),
      numFmt = "#0.00"
    )
    if (nrow(vif) > 0) {
      excel_critical_value(result$vif,
        workbook = wb, sheet = "VIF", title = toString(instruction_vif),
        comment = list(
          vif = instruction_vif[1],
          tolerance = instruction_vif[2],
          mean_vif = instruction_vif[3]
        ),
        numFmt = "#0.00"
      )
    }
    excel_critical_value(result$diagnostics,
      workbook = wb, sheet = "Diagnostics",
      comment = list(
        standard_residuals = "Standardized residuals are z scores: in a correct model about 5% of cases lie beyond +-1.96, 1% beyond +-2.58 and 0.1% beyond +-3.29. Values beyond +-1.96 are highlighted, but they are a concern only when many more than 5% of cases lie there; values beyond +-3.29 are outliers (Field et al., 2012)",
        student_residuals = "Studentized residuals indicate the ability of the model to predict that case. They follow a t distribution",
        cooks_distance = "Cook's distance measures the influence of a case on the model as a whole: its residual and leverage combined. Values > 1 are a concern (Cook and Weisberg, 1982).",
        hatvalues = "Hat values indicate leverage. The average leverage is p/n, with p the number of coefficients (the intercept included) and n the number of cases; with an intercept, values lie between 1/n and 1. Hoaglin and Welsch (1978) recommend investigating cases with values greater than twice the average (2p/n), Stevens (2002) greater than three times the average (3p/n)",
        dffits = "DFFITS: the change in the predicted value of a case when the case is left out of the model fit, in standard errors"
      ),
      critical = list(standard_residuals = c("<-1.96", ">1.96"), cooks_distance = ">1"),
      numFmt = "#0.00"
    )
    excel_critical_value(result$call, workbook = wb, sheet = "Call", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  return(result)
}
##########################################################################################
# POLYNOMIAL REGRESSION
##########################################################################################
# predictorlog<-cordata$predictor
# outcomelog<-cordata$outcome^2
# curvilinear=lm(outcomelog~predictorlog+I(1/predictorlog))
# curvilinear3=lm(outcomelog~predictorlog+I(predictorlog^2)+I(predictorlog^3))
# curvilinear2=lm(outcomelog~predictorlog+I(predictorlog^2))
# curvilinear1=lm(outcomelog~predictorlog)
