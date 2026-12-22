##########################################################################################
# REPORT HLR
##########################################################################################
#' @title Report multilevel model comparisons
#' @description Compares nested multilevel models of each outcome with likelihood-ratio tests: intercept only, random intercept, random intercept with the predictor and, when it can be fitted, random slope.
#' @param df data frame
#' @param corlist column numbers of the outcomes
#' @param factorlist column numbers of other columns whose missing values drop a row, such as the random effect; these columns are in no model
#' @param predictor name of the fixed predictor, which also gets the random slope
#' @param random_effect name of the grouping column of the random intercept and slope
#' @param file output filename, without extension
#' @param sheet name of the Excel sheet
#' @return data frame with one row per model and outcome: the outcome, the model, its fixed and random formulas, and the \code{anova} comparison (AIC, BIC, log likelihood, likelihood ratio and p value)
#' @details Each model is compared with the one above it by the likelihood-ratio test \eqn{L = 2(\ell_1 - \ell_0)}{L = 2 (logLik1 - logLik0)}, with its p value from \eqn{\chi^2}{chi2} with df the difference in the number of parameters. The rows that add the random intercept or the random slope test a variance at its boundary of 0, so their p value is too large (conservative): under the null hypothesis L follows \deqn{\frac{1}{2}\chi^2_{df-1} + \frac{1}{2}\chi^2_{df}}{0.5 chi2(df - 1) + 0.5 chi2(df)} so the right p value is half the printed one when one variance is added (Self & Liang, 1987).
#' @references Self, S. G., & Liang, K.-Y. (1987). Asymptotic properties of maximum likelihood estimators and likelihood ratio tests under nonstandard conditions. Journal of the American Statistical Association, 82(398), 605-610.
#' @importFrom nlme gls
#' @importFrom nlme lme
#' @importFrom plyr rbind.fill
#' @export
#' @examples
#' report_hlr(
#'   df = lme4::sleepstudy, corlist = 1, factorlist = 3,
#'   predictor = "Days", random_effect = "Subject"
#' )
report_hlr <- function(df, corlist, factorlist, predictor, random_effect, file = NULL, sheet = "report") {
  fbaseline <- fpredictor <- frandom_intercept <- frandom_slope <- anova <- NULL
  anova_comparisons <- data.frame()
  # pb<-txtProgressBar(min=0,max=length(corlist),style=3)
  counter <- 0
  for (i in corlist) {
    temp <- df[, c(i, factorlist, which(predictor == (names(df))))]
    temp <- temp[complete.cases(temp), ]
    counter <- counter + 1
    # setTxtProgressBar(pb,counter)
    dv <- names(df)[i]
    fbaseline <- formula(paste(dv, "~1"))
    fpredictor <- formula(paste(dv, "~", predictor))
    frandom_intercept <- formula(paste("~1|", random_effect))
    frandom_slope <- formula(paste("~", predictor, "|", random_effect))

    base <- nlme::gls(formula(fbaseline), method = "ML", data = temp)
    random_intercept <- nlme::lme(fixed = formula(fbaseline), random = frandom_intercept, data = temp, method = "ML")
    random_intercept_predictor <- nlme::lme(fixed = fpredictor, random = frandom_intercept, data = temp, method = "ML")
    fixed <- c(deparse(fbaseline), deparse(fbaseline), deparse(fpredictor))
    random <- c(NA, deparse(frandom_intercept), deparse(frandom_intercept))
    anova_intercept_predictor <- aor <- data.frame(
      fixed = fixed,
      random = random,
      anova(base, random_intercept, random_intercept_predictor)
    )
    res <- try(nlme::lme(fixed = fpredictor, random = frandom_slope, data = temp, method = "ML"), silent = TRUE)
    if (!class(res) == "try-error") {
      random_intercept_slope <- nlme::lme(fixed = fpredictor, random = frandom_slope, data = temp, method = "ML")
      anova_random_intercept_slope <- aor <- data.frame(
        fixed = c(fixed, deparse(fpredictor)),
        random = c(random, deparse(frandom_slope)),
        anova(base, random_intercept, random_intercept_predictor, random_intercept_slope)
      )
    }
    anova_comparisons <- plyr::rbind.fill(anova_comparisons, data.frame(dv = dv, model = row.names(aor), aor))
  }
  # close(pb)
  report_dataframe(anova_comparisons, sheet = sheet, file = file, type = "critical_value", critical = list(p.value = "<0.05"), comment = list(p.value = "Likelihood-ratio test against the model above. The random intercept and random slope rows test a variance at its boundary of 0, so their p value is too large: the mixture 0.5 P(chi2(df - 1) > L.Ratio) + 0.5 P(chi2(df) > L.Ratio) is right, half the p value when one variance is added"))
  return(anova_comparisons)
}
