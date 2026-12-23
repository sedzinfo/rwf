# Report a factorial, repeated measures or mixed ANOVA

Runs a factorial ANOVA for each dependent variable with
[`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html), for
between-subjects, within-subjects (repeated measures) and mixed designs,
and reports it with its assumption tests, effect sizes and post hoc
comparisons, written to an Excel file unless `file` is `NULL`.

## Usage

``` r
report_factorial_anova(
  df,
  dv,
  wid,
  within = NULL,
  within_full = NULL,
  between = NULL,
  within_covariates = NULL,
  between_covariates = NULL,
  observed = NULL,
  diff = NULL,
  reverse_diff = FALSE,
  type = 3,
  white.adjust = TRUE,
  detailed = TRUE,
  return_aov = TRUE,
  file = NULL,
  post_hoc_test = TRUE
)
```

## Source

A wrapper around
[`ez::ezANOVA`](https://rdrr.io/pkg/ez/man/ezANOVA.html) (Lawrence,
2026), with effect sizes from
[`sjstats::anova_stats`](https://strengejacke.github.io/sjstats/reference/anova_stats.html)
(Lüdecke, 2025) and post hoc comparisons from `emmeans` (Lenth &
Piaskowski, 2026).

## Arguments

- df:

  data frame in long format, with one row per observation

- dv:

  names of the dependent variables, each analyzed on its own

- wid:

  name of the column that identifies the participant

- within:

  names of the within-subjects factors

- within_full:

  names of all the within-subjects factors of the design, when `within`
  lists only some of them

- between:

  names of the between-subjects factors

- within_covariates:

  names of the within-subjects covariates, see Details

- between_covariates:

  names of the between-subjects covariates, see Details

- observed:

  names of the factors in `within` or `between` that are observed rather
  than manipulated, such as sex; they change the generalized eta squared

- diff:

  name of a within-subjects factor with two levels, not in `within`, to
  turn into a difference score, see Details

- reverse_diff:

  if `TRUE`, the difference score is the first level minus the second

- type:

  type of sums of squares: 1, 2 or 3

- white.adjust:

  if `TRUE`, heteroscedasticity-corrected (HC3) F tests when all factors
  are between-subjects, and no generalized eta squared in any design,
  see Details

- detailed:

  if `TRUE`, the ANOVA table has the sums of squares and the intercept

- return_aov:

  must be `TRUE`: the effect sizes and the post hoc comparisons come
  from the `aov` model of
  [`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html)

- file:

  output filename without extension, or `NULL` for no file

- post_hoc_test:

  if `TRUE`, the Excel file has the post hoc comparisons

## Value

list with

- omnibus:

  the ANOVA table of every dependent variable (`dv`), with `DFn` and
  `DFd` (degrees of freedom of the effect and the error), `SSn` and
  `SSd` (sums of squares, when reported), `F`, `p` and `ges`
  (generalized eta squared, when reported); Levene's test is added with
  the suffix `[L]`, Mauchly's test with `[M]`, and the sphericity
  corrections as `GGe`, `p[GG]`, `HFe` and `p[HF]`

- omnibus_effect_size:

  for every term, from
  [`sjstats::anova_stats()`](https://strengejacke.github.io/sjstats/reference/anova_stats.html),
  the eta squared, partial eta squared, omega squared, partial omega
  squared, epsilon squared, Cohen's f, observed power (the power at the
  effect size found), and the F (`statistic`) and p value (`p.value`) of
  the sequential (Type I) test without the HC3 correction

- post_hoc:

  pairwise comparisons for every main effect and interaction, with the
  estimate, standard error, degrees of freedom, t ratio and p value

- object:

  the output of
  [`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html) for every
  dependent variable, with the `aov` model and the effect sizes

## Details

In simple terms, the ANOVA tests whether the means differ across the
levels of several factors and their combinations; the report checks the
assumptions of the test and shows which conditions differ from which.

Before the analysis, the columns in `wid`, `within`, `within_full`,
`between`, `diff` and the covariates that are not numeric become
factors, and the data are averaged per participant and cell: if a
participant has several observations in a cell, the ANOVA uses their
mean, and the mean of each numeric covariate. Factors that are only in
`within_full` are averaged over, so the ANOVA and the post hoc
comparisons use the factors in `within` and `between`. The models are
fitted with sum-to-zero contrasts (`contr.sum`), which Type III sums of
squares need; the previous `contrasts` option is restored when the
function returns.

Assumption tests:

- Levene's test (between-subjects designs), as
  [`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html) computes
  it: centered on the medians (the Brown-Forsythe test), one test across
  all cells of the between-subjects factors, repeated on every row of
  the table. A significant result means that the variances differ across
  the cells.

- Mauchly's test (within-subjects factors with more than two levels): a
  significant result means that sphericity is violated; then use the
  Greenhouse-Geisser (`p[GG]`) or Huynh-Feldt (`p[HF]`) corrected p
  values.

[`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html) computes the
generalized eta squared (Bakeman, 2005) of each effect as \$\$\eta^2_G =
\frac{SS_n}{SS_n + \sum SS_d + SS\_{obs}}\$\$ where \\\sum SS_d\\ adds
up the different error sums of squares of the table and \\SS\_{obs}\\ is
the sum of \\SS_n\\ over the other effects that involve an `observed`
factor. It does so only with `white.adjust = FALSE`: with `TRUE`, the
default, the table has no `ges` in any design, `observed` changes
nothing, and when all factors are between-subjects the table has no sums
of squares either.

Covariates are handled as
[`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html) handles them,
a method it calls experimental: the dependent variable is adjusted for
each covariate before the ANOVA. A numeric covariate \\x\\ is fit as a
straight line, \$\$y\_{adjusted} = y - b (x - \bar{x})\$\$ where \\b\\
is the slope of the regression of \\y\\ on \\x\\. For a between-subjects
covariate the regression is fit across participants, on the mean \\y\\
of each participant; for a within-subjects covariate it is fit within
each participant, on the cell means, so each participant has their own
\\b\\ and \\\bar{x}\\. A covariate that is not numeric is a factor: the
values of each of its levels are moved so that the level means are
equal. Each covariate is fit on its own and the adjustments add up: the
between-subjects covariates on the data as they are, the within-subjects
covariates on the data adjusted for the between-subjects ones. The ANOVA
of the adjusted values gives the covariates no degrees of freedom: with
40 participants in 2 groups, the F test of the groups has 38 error
degrees of freedom, while the ANCOVA `lm(y ~ group + x)` has 37 and a
slightly different F.

With `diff`, the two levels of that factor are turned into one
difference score for each participant and cell of the other factors, \\d
= y_2 - y_1\\, the second level minus the first (\\y_1 - y_2\\ with
`reverse_diff = TRUE`), and the ANOVA analyzes \\d\\. The levels are in
the order of [`factor()`](https://rdrr.io/r/base/factor.html):
alphabetical or numeric, unless the column is a factor already. The
intercept then tests whether the mean difference is zero, and each
effect tests whether the difference changes with that factor: its
interaction with the `diff` factor in the full design.

The effect sizes in `omnibus_effect_size` are computed by
[`sjstats::anova_stats()`](https://strengejacke.github.io/sjstats/reference/anova_stats.html)
from the `aov` model, rounded to three decimals. They use sequential
(Type I) sums of squares and no heteroscedasticity correction, whatever
`type` and `white.adjust` are, so their F values can differ from those
in `omnibus` when the design is unbalanced or `white.adjust = TRUE`.

The post hoc comparisons are the `emmeans` pairwise comparisons for
every main effect and every interaction of the factors in `within` and
`between`, with the p values adjusted (Tukey) within each effect.

The Excel file has a sheet for the ANOVA table ("ANOVA within", "ANOVA
between" or "ANOVA"), "effect size", "post hoc" (if
`post_hoc_test = TRUE`), "descriptives" and "call".

## References

Bakeman, R. (2005). Recommended effect size statistics for repeated
measures designs. Behavior Research Methods, 37(3), 379-384.
[doi:10.3758/BF03192707](https://doi.org/10.3758/BF03192707)

Greenhouse, S. W., & Geisser, S. (1959). On methods in the analysis of
profile data. Psychometrika, 24(2), 95-112.
[doi:10.1007/BF02289823](https://doi.org/10.1007/BF02289823)

Huynh, H., & Feldt, L. S. (1976). Estimation of the Box correction for
degrees of freedom from sample data in randomized block and split-plot
designs. Journal of Educational Statistics, 1(1), 69-82.
[doi:10.3102/10769986001001069](https://doi.org/10.3102/10769986001001069)

Lawrence, M. A. (2026). ez: Easy analysis and visualization of factorial
experiments (R package version 4.5-0).
[doi:10.32614/CRAN.package.ez](https://doi.org/10.32614/CRAN.package.ez)

Lenth, R., & Piaskowski, J. (2026). emmeans: Estimated marginal means,
aka least-squares means (R package version 2.0.4).
[doi:10.32614/CRAN.package.emmeans](https://doi.org/10.32614/CRAN.package.emmeans)

Long, J. S., & Ervin, L. H. (2000). Using heteroscedasticity consistent
standard errors in the linear regression model. The American
Statistician, 54(3), 217-224.
[doi:10.1080/00031305.2000.10474549](https://doi.org/10.1080/00031305.2000.10474549)

Lüdecke, D. (2025). sjstats: Statistical functions for regression models
(R package version 0.19.1).
[doi:10.5281/zenodo.1284472](https://doi.org/10.5281/zenodo.1284472)

Mauchly, J. W. (1940). Significance test for sphericity of a normal
n-variate distribution. The Annals of Mathematical Statistics, 11(2),
204-209.
[doi:10.1214/aoms/1177731915](https://doi.org/10.1214/aoms/1177731915)

## Examples

``` r
# 36 participants: B1 and B2 vary between participants (4 per cell),
# W1 and W2 vary within participants (every participant has all 9 conditions)
set.seed(12345)
df <- expand.grid(
  W1 = c("A", "B", "C"), W2 = c("D", "E", "F"), id = 1:36,
  stringsAsFactors = FALSE
)
df$B1 <- c("G", "H", "I")[(df$id - 1) %% 3 + 1]
df$B2 <- c("J", "K", "L")[(df$id - 1) %/% 3 %% 3 + 1]
df <- df[, c("id", "B1", "B2", "W1", "W2")]
correlation_matrix <- matrix(0.01, ncol = 4, nrow = 4)
diag(correlation_matrix) <- 1
dvs <- generate_correlation_matrix(correlation_matrix, nrows = nrow(df)) + 10
names(dvs) <- paste0("DV", 1:4)
df <- data.frame(df, dvs)
# DV1 differs across the levels of W1 and B1
df$DV1 <- df$DV1 + match(df$W1, c("A", "B", "C")) + match(df$B1, c("G", "H", "I"))
# within-subjects design
r1 <- report_factorial_anova(
  df = df, wid = "id", dv = c("DV1", "DV2"),
  within = c("W1", "W2"), within_full = c("W1", "W2"),
  file = file.path(tempdir(), "anova_within")
)
#> Warning: Collapsing data to cell means first using variables supplied to "within_full", then collapsing the resulting means to means for the cells supplied to "within".
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> Warning: Collapsing data to cell means first using variables supplied to "within_full", then collapsing the resulting means to means for the cells supplied to "within".
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
# between-subjects design
r2 <- report_factorial_anova(
  df = df, wid = "id", dv = c("DV1", "DV2"),
  between = c("B1", "B2"),
  file = file.path(tempdir(), "anova_between")
)
#> Coefficient covariances computed by hccm()
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> Coefficient covariances computed by hccm()
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
# mixed design
r3 <- report_factorial_anova(
  df = df, wid = "id", dv = c("DV1", "DV2"),
  within = c("W1", "W2"), within_full = c("W1", "W2"),
  between = c("B1", "B2"),
  file = file.path(tempdir(), "anova_mixed"),
  post_hoc_test = FALSE
)
#> Warning: Collapsing data to cell means first using variables supplied to "within_full", then collapsing the resulting means to means for the cells supplied to "within".
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> Warning: Collapsing data to cell means first using variables supplied to "within_full", then collapsing the resulting means to means for the cells supplied to "within".
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
# within-subjects design with within-subjects covariates
r4 <- report_factorial_anova(
  df = df, wid = "id", dv = c("DV1", "DV2"),
  within = c("W1", "W2"), within_full = c("W1", "W2"),
  within_covariates = c("DV3", "DV4"),
  file = file.path(tempdir(), "anova_within_cov")
)
#> Warning: Implementation of ANCOVA in this version of ez is experimental and not yet fully validated. Also, note that ANCOVA is intended purely as a tool to increase statistical power; ANCOVA can not eliminate confounds in the data. Specifically, covariates should: (1) be uncorrelated with other predictors and (2) should have effects on the DV that are independent of other predictors. Failure to meet these conditions may dramatically increase the rate of false-positives.
#> Warning: Covariate"DV3" is numeric and will therefore be fit to a linear effect.
#> Warning: Covariate"DV4" is numeric and will therefore be fit to a linear effect.
#> Warning: Collapsing data to cell means first using variables supplied to "within_full", then collapsing the resulting means to means for the cells supplied to "within".
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
#> Warning: Implementation of ANCOVA in this version of ez is experimental and not yet fully validated. Also, note that ANCOVA is intended purely as a tool to increase statistical power; ANCOVA can not eliminate confounds in the data. Specifically, covariates should: (1) be uncorrelated with other predictors and (2) should have effects on the DV that are independent of other predictors. Failure to meet these conditions may dramatically increase the rate of false-positives.
#> Warning: Covariate"DV3" is numeric and will therefore be fit to a linear effect.
#> Warning: Covariate"DV4" is numeric and will therefore be fit to a linear effect.
#> Warning: Collapsing data to cell means first using variables supplied to "within_full", then collapsing the resulting means to means for the cells supplied to "within".
#> NOTE: Results may be misleading due to involvement in interactions
#> NOTE: Results may be misleading due to involvement in interactions
# the difference between the levels E and D of W2, and how it changes across W1
r5 <- report_factorial_anova(
  df = df[df$W2 %in% c("D", "E"), ], wid = "id", dv = "DV1",
  within = "W1", diff = "W2"
)
#> Warning: Collapsing "W2" to a difference score ("E"-"D") prior to computing statistics.
```
