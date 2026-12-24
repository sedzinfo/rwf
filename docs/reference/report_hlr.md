# Report multilevel model comparisons

Compares nested multilevel models of each outcome with likelihood-ratio
tests: intercept only, random intercept, random intercept with the
predictor and, when it can be fitted, random slope.

## Usage

``` r
report_hlr(
  df,
  corlist,
  factorlist,
  predictor,
  random_effect,
  file = NULL,
  sheet = "report"
)
```

## Arguments

- df:

  data frame

- corlist:

  column numbers of the outcomes

- factorlist:

  column numbers of other columns whose missing values drop a row, such
  as the random effect; these columns are in no model

- predictor:

  name of the fixed predictor, which also gets the random slope

- random_effect:

  name of the grouping column of the random intercept and slope

- file:

  output filename, without extension

- sheet:

  name of the Excel sheet

## Value

data frame with one row per model and outcome: the outcome, the model,
its fixed and random formulas, and the `anova` comparison (AIC, BIC, log
likelihood, likelihood ratio and p value)

## Details

Each model is compared with the one above it by the likelihood-ratio
test \\L = 2(\ell_1 - \ell_0)\\, with its p value from \\\chi^2\\ with
df the difference in the number of parameters. The rows that add the
random intercept or the random slope test a variance at its boundary of
0, so their p value is too large (conservative): under the null
hypothesis L follows \$\$\frac{1}{2}\chi^2\_{df-1} +
\frac{1}{2}\chi^2\_{df}\$\$ so the right p value is half the printed one
when one variance is added (Self & Liang, 1987).

## References

Self, S. G., & Liang, K.-Y. (1987). Asymptotic properties of maximum
likelihood estimators and likelihood ratio tests under nonstandard
conditions. Journal of the American Statistical Association, 82(398),
605-610.

## Examples

``` r
report_hlr(
  df = lme4::sleepstudy, corlist = 1, factorlist = 3,
  predictor = "Days", random_effect = "Subject"
)
#>         dv                      model           fixed          random                                                                                                call Model df  AIC  BIC logLik
#> 1 Reaction                       base    Reaction ~ 1            <NA>                                   nlme::gls(model = formula(fbaseline), data = temp, method = "ML")     1  2 1965 1971 -980.5
#> 2 Reaction           random_intercept    Reaction ~ 1    ~1 | Subject lme.formula(fixed = formula(fbaseline), data = temp, random = frandom_intercept,     method = "ML")     2  3 1917 1926 -955.3
#> 3 Reaction random_intercept_predictor Reaction ~ Days    ~1 | Subject         lme.formula(fixed = fpredictor, data = temp, random = frandom_intercept,     method = "ML")     3  4 1802 1815 -897.0
#> 4 Reaction     random_intercept_slope Reaction ~ Days ~Days | Subject             lme.formula(fixed = fpredictor, data = temp, random = frandom_slope,     method = "ML")     4  6 1764 1783 -876.0
#>     Test L.Ratio                          p.value
#> 1             NA                               NA
#> 2 1 vs 2   50.51 0.000000000001186864594487912234
#> 3 2 vs 3  116.46 0.000000000000000000000000003764
#> 4 3 vs 4   42.14 0.000000000707241255563626742076
```
