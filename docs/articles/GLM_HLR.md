# Hierarchical linear regression

## Description

This shows the output of the Hierarchical Linear Regression (HLR)
function `report_hlr` from the package rwf. It is for nested data, in
which the observations come in groups, such as repeated measurements of
the same people or students in schools. For each outcome it fits a
series of nested multilevel models, from an intercept only to a random
slope for each group, and compares them with likelihood-ratio tests.
Hierarchical refers to the nesting of the data, not to entering
predictors in blocks: `report_hlr` gives no R² or change in R².

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_HLR.R)

## The models

For an outcome y and a predictor x, with observation i in group j,
`report_hlr` fits four models by maximum likelihood, the first with
[`nlme::gls()`](https://rdrr.io/pkg/nlme/man/gls.html) and the others
with [`nlme::lme()`](https://rdrr.io/pkg/nlme/man/lme.html):

| Model                        | Formula                                                       |
|------------------------------|---------------------------------------------------------------|
| `base`                       | y\_{ij}=\beta_0+e\_{ij}                                       |
| `random_intercept`           | y\_{ij}=\beta_0+u\_{0j}+e\_{ij}                               |
| `random_intercept_predictor` | y\_{ij}=\beta_0+\beta_1x\_{ij}+u\_{0j}+e\_{ij}                |
| `random_intercept_slope`     | y\_{ij}=\beta_0+\beta_1x\_{ij}+u\_{0j}+u\_{1j}x\_{ij}+e\_{ij} |

The residuals e\_{ij} are normal with variance \sigma^2, and the group
effects u\_{0j} (the intercept of each group) and u\_{1j} (the slope of
each group) are normal with mean 0 and variances and a covariance of
their own. The last model is left out when it can’t be fitted.

[`anova()`](https://rdrr.io/r/stats/anova.html) compares each model with
the one above it. With \ell the log likelihood of a model, k its number
of parameters and N the number of observations:

LR=2\left(\ell_m-\ell\_{m-1}\right),\qquad df=k_m-k\_{m-1},\qquad
AIC=-2\ell+2k,\qquad BIC=-2\ell+k\log N

and the p value is P\left(\chi^2\_{df}\geq LR\right). A small p value
means the larger model fits better, and so do smaller AIC and BIC. The
tests of a random effect (`random_intercept` against `base`, and
`random_intercept_slope` against the model above it) put a variance at
its lower limit of 0, where the \chi^2 distribution gives p values that
are too large, so these tests are conservative (Pinheiro & Bates, 2000).

## Arguments

- `df`: the data, one row per observation.
- `corlist`: the column numbers of the outcomes; each outcome gets its
  own models.
- `predictor`: the name of the predictor column.
- `random_effect`: the name of the column that holds the groups.
- `factorlist`: the column numbers of further columns to keep. They are
  in no model: rows with a missing value in them, in the outcome or in
  the predictor are dropped first. The models find their variables only
  in these columns, so the group column has to be one of them, unless it
  is the predictor.
- `file` and `sheet`: with `file`, the table is also written to an Excel
  file, with p values below .05 marked.

## Report HLR

The built-in `ChickWeight` data hold the weight in grams of 50 chicks,
weighed up to 12 times from hatching to day 21: 578 weighings, nested in
chicks. The outcome is `weight` (column 1), the predictor is `Time` in
days, and the chicks are the groups, so `Chick` (column 3) is the random
effect and is given in `factorlist` too.

``` r
result <- report_hlr(
  df = ChickWeight, corlist = 1, factorlist = 3,
  predictor = "Time", random_effect = "Chick"
)
result[, names(result) != "call"]
```

    ##       dv                      model         fixed        random Model df      AIC      BIC    logLik   Test  L.Ratio       p.value
    ## 1 weight                       base    weight ~ 1          <NA>     1  2 6572.121 6580.840 -3284.061              NA            NA
    ## 2 weight           random_intercept    weight ~ 1    ~1 | Chick     2  3 6554.811 6567.889 -3274.405 1 vs 2  19.3103  1.111052e-05
    ## 3 weight random_intercept_predictor weight ~ Time    ~1 | Chick     3  4 5630.344 5647.782 -2811.172 2 vs 3 926.4667 1.731269e-203
    ## 4 weight     random_intercept_slope weight ~ Time ~Time | Chick     4  6 4841.845 4868.003 -2414.923 3 vs 4 792.4986 8.149253e-173

The table has one row per model. It also has a `call` column with the
`nlme` call of each model, left out here to fit the page. Each
likelihood-ratio test (`L.Ratio`) compares a model with the one above
it. All three are significant: the chicks differ in weight
(`random_intercept`), weight rises with time
(`random_intercept_predictor`), and the chicks grow at different rates
(`random_intercept_slope`). AIC and BIC fall at every step, so the
random slope model fits best.

## References

Pinheiro, J. C., & Bates, D. M. (2000). *Mixed-effects models in S and
S-PLUS*. Springer.
