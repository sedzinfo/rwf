# Correlation

## Description

This shows the output of correlation functions from the package rwf. The
functions include a correlation heatmap plotter, power analysis for
correlation tests, a full bivariate correlation report (r, p, CI,
adjusted p and sample size, all as lower-triangle matrices), and special
correlation types for dichotomous and ordinal data (tetrachoric,
polychoric, biserial, polyserial).

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_CORRELATION.R)

## Theoretical Background

### Pearson, Spearman, and Kendall correlation

The Pearson correlation coefficient measures *linear* association:

r = \frac{\sum (x_i-\bar x)(y_i-\bar y)}{\sqrt{\sum(x_i-\bar
x)^2}\sqrt{\sum(y_i-\bar y)^2}}

Spearman’s \rho and Kendall’s \tau instead correlate the *ranks* of the
data, making them robust to outliers and appropriate for
monotonic-but-not-linear relationships or ordinal data.

### Multiple-comparison adjustment

When many pairwise correlations are tested at once (as in a full
correlation matrix), the chance of at least one false positive grows
with the number of tests. `report_correlation` adjusts p-values (Holm by
default; also supports Bonferroni, Hochberg, BH/FDR, etc.) so the
reported significance accounts for the whole matrix, not just one pair
at a time.

### Statistical power for a correlation test

Power is the probability of detecting a true effect of a given size. For
a bivariate correlation, power depends on the sample size n, the true
correlation r, and the significance threshold \alpha — `compute_power_r`
sweeps over n (via
[`pwr::pwr.r.test`](https://rdrr.io/pkg/pwr/man/pwr.r.test.html)) to
show how power accumulates as sample size grows for a fixed r.

### Tetrachoric, polychoric, biserial, and polyserial correlation

Pearson correlation assumes continuous, normally distributed variables.
When one or both variables are discrete, the naive Pearson correlation
on the raw 0/1 or ordinal codes systematically *underestimates* the true
association between the underlying continuous constructs. Four
corrections exist depending on variable types:

| Correlation | X | Y |
|----|----|----|
| Tetrachoric | dichotomous (assumed to reflect an underlying continuous, normal latent variable) | dichotomous |
| Polychoric | ordinal (few categories) | ordinal |
| Biserial | continuous | dichotomous |
| Polyserial | continuous | ordinal |

All four estimate the correlation between the *latent continuous*
variables assumed to underlie the observed discrete/dichotomous scores,
rather than the raw observed correlation.

------------------------------------------------------------------------

## Correlation Matrix Plot

`plot_corrplot` draws a correlation matrix as a color-coded, annotated
heatmap — a symmetric matrix shows one triangle (the other holds the
same values), while a table of the correlations between two sets of
variables, such as the polyserial and biserial tables below, shows every
cell.

[`plot_corrplot`](https://sedzinfo.github.io/rwf/reference/plot_corrplot.md)`(``stats``::`[`cor`](https://rdrr.io/r/stats/cor.html)`(``mtcars``)``, title ``=`` ``"mtcars correlation matrix"``)`

![Heatmap of the correlations of the 11 mtcars variables, one triangle
with the coefficients in the cells, blue for positive and red for
negative: mpg correlates negatively with cyl, disp, hp and
wt.](GLM_CORRELATION_files/figure-html/plot_corrplot-1.png)

Blue cells indicate positive correlation, red negative, and white
near-zero — `fill_limits` controls the midpoint and endpoints of this
gradient (default `c(-1, 0, 1)`).

## Power Analysis for Correlation

`compute_power_r` sweeps sample size from 10 up to `n` and computes the
statistical power to detect a correlation of magnitude `r` at the given
significance level, via
[`pwr::pwr.r.test`](https://rdrr.io/pkg/pwr/man/pwr.r.test.html).

`result`` ``<-`` `[`compute_power_r`](https://sedzinfo.github.io/rwf/reference/compute_power_r.md)`(``n ``=`` ``100``, r ``=`` ``0.5``, sig.level ``=`` ``0.05``, alternative ``=`` ``"two.sided"``)`` ``result``$``plot`

![Power curve for r = 0.5 and alpha = 0.05: power rises from about 0.33
with 10 observations and comes close to 1 above 50
observations.](GLM_CORRELATION_files/figure-html/compute_power_r-1.png)

[`head`](https://rdrr.io/r/utils/head.html)`(``result``$``power_table``)`

    ##    n   r    p     power alternative                                                              method
    ## 1 10 0.5 0.05 0.3290749   two.sided approximate correlation power calculation (arctangh transformation)
    ## 2 11 0.5 0.05 0.3650995   two.sided approximate correlation power calculation (arctangh transformation)
    ## 3 12 0.5 0.05 0.4001745   two.sided approximate correlation power calculation (arctangh transformation)
    ## 4 13 0.5 0.05 0.4341885   two.sided approximate correlation power calculation (arctangh transformation)
    ## 5 14 0.5 0.05 0.4670576   two.sided approximate correlation power calculation (arctangh transformation)
    ## 6 15 0.5 0.05 0.4987194   two.sided approximate correlation power calculation (arctangh transformation)

Power climbs steeply then flattens as it approaches 1 — the sample size
at which the curve crosses the conventional 0.80 threshold is the
minimum recommended sample for reliably detecting an effect of this
size.

`compute_power_r_matrix` applies this to an entire correlation matrix at
once, running the power sweep for the matrix’s minimum, maximum, mean,
and median absolute correlation (off-diagonal), and arranging all four
power curves in one multiplot — a quick way to see the range of power
your dataset’s correlations imply.

`result_matrix`` ``<-`` `[`compute_power_r_matrix`](https://sedzinfo.github.io/rwf/reference/compute_power_r_matrix.md)`(``m ``=`` ``stats``::`[`cor`](https://rdrr.io/r/stats/cor.html)`(``mtcars``, use ``=`` ``"pairwise.complete.obs"``)``, n ``=`` ``100``)`

![Four power curves, for the smallest, largest, mean and median absolute
correlation of mtcars (r = 0.06, 0.9, 0.56 and 0.59): the smallest stays
near 0.05 up to 100 observations, the others come close to 1 within
40.](GLM_CORRELATION_files/figure-html/compute_power_r_matrix-1.png)

`result_matrix``$``plot`

    ## [[1]]

## Full Correlation Report

`report_correlation` wraps
[`psych::corr.test`](https://rdrr.io/pkg/psych/man/corr.test.html) and
returns every quantity you’d need for a correlation table in a paper: r,
r², p (raw and adjusted), t, n, and SE — each as a lower-triangle matrix
— plus confidence intervals and (optionally) all pairwise scatterplots.

`result`` ``<-`` `[`report_correlation`](https://sedzinfo.github.io/rwf/reference/report_correlation.md)`(``x ``=`` ``mtcars``[``, ``1``:``5``]``, scatterplot ``=`` ``TRUE``)`

![Heatmap of the Pearson correlations of mpg, cyl, disp, hp and drat,
one triangle with the coefficients in the cells: mpg correlates
negatively with cyl, disp and hp, which correlate positively with each
other.](GLM_CORRELATION_files/figure-html/report_correlation-1.png)![Scatterplot
of cyl against mpg with a regression line, its confidence band and
histograms on the margins: r =
-0.85.](GLM_CORRELATION_files/figure-html/report_correlation-2.png)![The
same scatterplot for disp against mpg: r =
-0.85.](GLM_CORRELATION_files/figure-html/report_correlation-3.png)![The
same scatterplot for hp against mpg: r =
-0.78.](GLM_CORRELATION_files/figure-html/report_correlation-4.png)![The
same scatterplot for drat against mpg: r =
0.68.](GLM_CORRELATION_files/figure-html/report_correlation-5.png)![The
same scatterplot for disp against cyl: r =
0.90.](GLM_CORRELATION_files/figure-html/report_correlation-6.png)![The
same scatterplot for hp against cyl: r =
0.83.](GLM_CORRELATION_files/figure-html/report_correlation-7.png)![The
same scatterplot for drat against cyl: r =
-0.70.](GLM_CORRELATION_files/figure-html/report_correlation-8.png)![The
same scatterplot for hp against disp: r =
0.79.](GLM_CORRELATION_files/figure-html/report_correlation-9.png)![The
same scatterplot for drat against disp: r =
-0.71.](GLM_CORRELATION_files/figure-html/report_correlation-10.png)![The
same scatterplot for drat against hp: r =
-0.45.](GLM_CORRELATION_files/figure-html/report_correlation-11.png)

`result``$``r_lower`

    ##             mpg        cyl       disp         hp drat
    ## mpg          NA         NA         NA         NA   NA
    ## cyl  -0.8521620         NA         NA         NA   NA
    ## disp -0.8475514  0.9020329         NA         NA   NA
    ## hp   -0.7761684  0.8324475  0.7909486         NA   NA
    ## drat  0.6811719 -0.6999381 -0.7102139 -0.4487591   NA

`result``$``p_lower`

    ##               mpg          cyl         disp          hp drat
    ## mpg            NA           NA           NA          NA   NA
    ## cyl  6.112687e-10           NA           NA          NA   NA
    ## disp 9.380327e-10 1.802838e-12           NA          NA   NA
    ## hp   1.787835e-07 3.477861e-09 7.142679e-08          NA   NA
    ## drat 1.776240e-05 8.244636e-06 5.282022e-06 0.009988772   NA

`result``$``p_lower_adjusted`

    ##               mpg          cyl         disp          hp drat
    ## mpg            NA           NA           NA          NA   NA
    ## cyl  5.501418e-09           NA           NA          NA   NA
    ## disp 7.504261e-09 1.802838e-11           NA          NA   NA
    ## hp   8.939176e-07 2.434502e-08 4.285607e-07          NA   NA
    ## drat 3.552480e-05 2.473391e-05 2.112809e-05 0.009988772   NA

`result``$``n_lower`

    ##    n
    ## 1 32

[`head`](https://rdrr.io/r/utils/head.html)`(``result``$``ci``)`

    ##               lower          r      upper            p  lower.adj  upper.adj
    ## mpg-cyl  -0.9257694 -0.8521620 -0.7163171 6.112687e-10 -0.9445783 -0.6345981
    ## mpg-disp -0.9233594 -0.8475514 -0.7081376 9.380327e-10 -0.9419593 -0.6289245
    ## mpg-hp   -0.8852686 -0.7761684 -0.5860994 1.787835e-07 -0.9076427 -0.5060014
    ## mpg-drat  0.4360484  0.6811719  0.8322010 1.776240e-05  0.3927768  0.8475854
    ## cyl-disp  0.8072442  0.9020329  0.9514607 1.802838e-12  0.7450654  0.9643285
    ## cyl-hp    0.6816016  0.8324475  0.9154223 3.477861e-09  0.6021508  0.9348563

The `scatterplot` argument (when `TRUE`) additionally returns a full set
of pairwise scatterplots (via `plot_scatterplot`), so you can visually
confirm that a Pearson correlation is appropriate (i.e. the relationship
looks linear, without strong outliers) before trusting the numeric
table.

## Tetrachoric, Polychoric, Biserial, and Polyserial Correlation

`report_choric_serial` dispatches to the appropriate `psych` function
based on `type`, and produces both a correlation heatmap and (when
`file` is set) an Excel export.

The tetrachoric correlations use
[`psych::lsat6`](https://rdrr.io/pkg/psych/man/bock.table.html), the
right (1) and wrong (0) answers of 1,000 people to five items of the Law
School Admission Test. The polychoric correlations use the five
agreeableness items of
[`psych::bfi`](https://rdrr.io/pkg/psych/man/bfi.html), answered by
2,800 people on a six-point scale; A1 (“Am indifferent to the feelings
of others”) is worded the other way round, so it correlates negatively
with the rest. Each table is followed by the Pearson correlations of the
same codes.

`binary_data`` ``<-`` ``psych``::`[`lsat6`](https://rdrr.io/pkg/psych/man/bock.table.html)` ``ordinal_data`` ``<-`` ``psych``::`[`bfi`](https://rdrr.io/pkg/psych/man/bfi.html)`[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A1"``, ``"A2"``, ``"A3"``, ``"A4"``, ``"A5"``)``]`

`result_tetrachoric`` ``<-`` `[`report_choric_serial`](https://sedzinfo.github.io/rwf/reference/report_choric_serial.md)`(``x ``=`` ``binary_data``, type ``=`` ``"tetrachoric"``)`

![Heatmap of the tetrachoric correlations of the five LSAT items Q1 to
Q5, one triangle: all small and positive, from 0.07 to
0.23.](GLM_CORRELATION_files/figure-html/tetrachoric-1.png)

[`round`](https://rdrr.io/r/base/Round.html)`(``result_tetrachoric``$``rho``, ``2``)`

    ##      Q1   Q2   Q3   Q4   Q5
    ## Q1 1.00 0.17 0.23 0.11 0.07
    ## Q2 0.17 1.00 0.19 0.11 0.17
    ## Q3 0.23 0.19 1.00 0.19 0.11
    ## Q4 0.11 0.11 0.19 1.00 0.20
    ## Q5 0.07 0.17 0.11 0.20 1.00

[`round`](https://rdrr.io/r/base/Round.html)`(``stats``::`[`cor`](https://rdrr.io/r/stats/cor.html)`(``binary_data``)``, ``2``)`

    ##      Q1   Q2   Q3   Q4   Q5
    ## Q1 1.00 0.07 0.10 0.04 0.02
    ## Q2 0.07 1.00 0.11 0.06 0.09
    ## Q3 0.10 0.11 1.00 0.11 0.05
    ## Q4 0.04 0.06 0.11 1.00 0.10
    ## Q5 0.02 0.09 0.05 0.10 1.00

`result_polychoric`` ``<-`` `[`report_choric_serial`](https://sedzinfo.github.io/rwf/reference/report_choric_serial.md)`(``x ``=`` ``ordinal_data``, type ``=`` ``"polychoric"``)`

![Heatmap of the polychoric correlations of the agreeableness items A1
to A5, one triangle: A1 correlates negatively with the others, -0.18 to
-0.41, and A2 to A5 positively with each other, 0.36 to
0.57.](GLM_CORRELATION_files/figure-html/polychoric-1.png)

[`round`](https://rdrr.io/r/base/Round.html)`(``result_polychoric``$``rho``, ``2``)`

    ##       A1    A2    A3    A4    A5
    ## A1  1.00 -0.41 -0.32 -0.18 -0.23
    ## A2 -0.41  1.00  0.56  0.39  0.45
    ## A3 -0.32  0.56  1.00  0.41  0.57
    ## A4 -0.18  0.39  0.41  1.00  0.36
    ## A5 -0.23  0.45  0.57  0.36  1.00

[`round`](https://rdrr.io/r/base/Round.html)`(``stats``::`[`cor`](https://rdrr.io/r/stats/cor.html)`(``ordinal_data``, use ``=`` ``"pairwise.complete.obs"``)``, ``2``)`

    ##       A1    A2    A3    A4    A5
    ## A1  1.00 -0.34 -0.27 -0.15 -0.18
    ## A2 -0.34  1.00  0.49  0.34  0.39
    ## A3 -0.27  0.49  1.00  0.36  0.50
    ## A4 -0.15  0.34  0.36  1.00  0.31
    ## A5 -0.18  0.39  0.50  0.31  1.00

Polyserial and biserial correlations take continuous variables in `x`
and discrete ones in `y`: here the continuous `mpg`, `hp` and `wt` of
`mtcars`, against its ordered `cyl`, `gear` and `carb`, and its binary
`am` and `vs`.

`result_polyserial`` ``<-`` `[`report_choric_serial`](https://sedzinfo.github.io/rwf/reference/report_choric_serial.md)`(``x ``=`` ``mtcars``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"mpg"``, ``"hp"``, ``"wt"``)``]``, y ``=`` ``mtcars``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"cyl"``, ``"gear"``, ``"carb"``)``]``, type ``=`` ``"polyserial"``)`

![Heatmap of the polyserial correlations of mpg, hp and wt with cyl,
gear and carb, all nine cells: the strongest are those of cyl with mpg
(-0.98), hp (0.96) and wt
(0.90).](GLM_CORRELATION_files/figure-html/polyserial-1.png)

`result_polyserial`

    ##             mpg         hp         wt
    ## cyl  -0.9829243  0.9601846  0.9025680
    ## gear  0.5472949 -0.1432427 -0.6646682
    ## carb -0.6003962  0.8171430  0.4660035

`result_biserial`` ``<-`` `[`report_choric_serial`](https://sedzinfo.github.io/rwf/reference/report_choric_serial.md)`(``x ``=`` ``mtcars``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"mpg"``, ``"hp"``, ``"wt"``)``]``, y ``=`` ``mtcars``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"am"``, ``"vs"``)``]``, type ``=`` ``"biserial"``)`

![Heatmap of the biserial correlations of mpg, hp and wt with am and vs,
all six cells: from -0.90 for hp and vs to 0.82 for mpg and
vs.](GLM_CORRELATION_files/figure-html/biserial-1.png)

`result_biserial`

    ##         mpg         hp         wt
    ## am 0.747553 -0.3030981 -0.8630359
    ## vs 0.822836 -0.8960168 -0.6876172

Every tetrachoric and polychoric correlation above is larger in absolute
value than the Pearson correlation of the same codes: the tetrachoric
ones 1.6 to 2.8 times as large, the polychoric ones 13% to 26% larger.
Coarse categories attenuate the Pearson correlation, and the
latent-variable correction described above undoes this; it is not an
inflation artifact.

------------------------------------------------------------------------

## Conclusion

`plot_corrplot` gives a quick visual read of a correlation matrix;
`compute_power_r`/`compute_power_r_matrix` tell you whether your sample
size is adequate to detect the correlations you care about;
`report_correlation` produces a full, publication-ready correlation
table with multiple-comparison-adjusted significance; and
`report_choric_serial` extends correlation analysis to dichotomous and
ordinal variables via their appropriate latent-variable estimators.

------------------------------------------------------------------------

*Rendered with R 4.6.2*
