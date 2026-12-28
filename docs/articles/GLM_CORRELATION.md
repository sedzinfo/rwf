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

| Correlation | X                                                                                 | Y           |
|-------------|-----------------------------------------------------------------------------------|-------------|
| Tetrachoric | dichotomous (assumed to reflect an underlying continuous, normal latent variable) | dichotomous |
| Polychoric  | ordinal (few categories)                                                          | ordinal     |
| Biserial    | continuous                                                                        | dichotomous |
| Polyserial  | continuous                                                                        | ordinal     |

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

``` r
plot_corrplot(stats::cor(mtcars), title = "mtcars correlation matrix")
```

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

``` r
result <- compute_power_r(n = 100, r = 0.5, sig.level = 0.05, alternative = "two.sided")
result$plot
```

![Power curve for r = 0.5 and alpha = 0.05: power rises from about 0.33
with 10 observations and comes close to 1 above 50
observations.](GLM_CORRELATION_files/figure-html/compute_power_r-1.png)

``` r
head(result$power_table)
```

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
and median absolute correlation (off-diagonal), and drawing all four
power curves in one multiplot — a quick way to see the range of power
your dataset’s correlations imply.

``` r
result_matrix <- compute_power_r_matrix(m = stats::cor(mtcars, use = "pairwise.complete.obs"), n = 100)
```

![Four power curves, for the smallest, largest, mean and median absolute
correlation of mtcars (r = 0.06, 0.9, 0.56 and 0.59): the smallest stays
near 0.05 up to 100 observations, the others come close to 1 within
40.](GLM_CORRELATION_files/figure-html/compute_power_r_matrix-1.png)

## Full Correlation Report

`report_correlation` wraps
[`psych::corr.test`](https://rdrr.io/pkg/psych/man/corr.test.html) and
returns every quantity you’d need for a correlation table in a paper: r,
r², p (raw and adjusted), t, n, and SE — each as a lower-triangle matrix
(n as a single number when all pairs have the same n, as here) — plus
confidence intervals. It also draws the heatmap and, optionally, all
pairwise scatterplots.

``` r
result <- report_correlation(x = mtcars[, 1:5], scatterplot = TRUE)
```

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

``` r
result$r_lower
```

    ##             mpg        cyl       disp         hp drat
    ## mpg          NA         NA         NA         NA   NA
    ## cyl  -0.8521620         NA         NA         NA   NA
    ## disp -0.8475514  0.9020329         NA         NA   NA
    ## hp   -0.7761684  0.8324475  0.7909486         NA   NA
    ## drat  0.6811719 -0.6999381 -0.7102139 -0.4487591   NA

``` r
result$p_lower
```

    ##               mpg          cyl         disp          hp drat
    ## mpg            NA           NA           NA          NA   NA
    ## cyl  6.112687e-10           NA           NA          NA   NA
    ## disp 9.380327e-10 1.802838e-12           NA          NA   NA
    ## hp   1.787835e-07 3.477861e-09 7.142679e-08          NA   NA
    ## drat 1.776240e-05 8.244636e-06 5.282022e-06 0.009988772   NA

``` r
result$p_lower_adjusted
```

    ##               mpg          cyl         disp          hp drat
    ## mpg            NA           NA           NA          NA   NA
    ## cyl  5.501418e-09           NA           NA          NA   NA
    ## disp 7.504261e-09 1.802838e-11           NA          NA   NA
    ## hp   8.939176e-07 2.434502e-08 4.285607e-07          NA   NA
    ## drat 3.552480e-05 2.473391e-05 2.112809e-05 0.009988772   NA

``` r
result$n_lower
```

    ##    n
    ## 1 32

``` r
head(result$ci)
```

    ##               lower          r      upper            p  lower.adj  upper.adj
    ## mpg-cyl  -0.9257694 -0.8521620 -0.7163171 6.112687e-10 -0.9445783 -0.6345981
    ## mpg-disp -0.9233594 -0.8475514 -0.7081376 9.380327e-10 -0.9419593 -0.6289245
    ## mpg-hp   -0.8852686 -0.7761684 -0.5860994 1.787835e-07 -0.9076427 -0.5060014
    ## mpg-drat  0.4360484  0.6811719  0.8322010 1.776240e-05  0.3927768  0.8475854
    ## cyl-disp  0.8072442  0.9020329  0.9514607 1.802838e-12  0.7450654  0.9643285
    ## cyl-hp    0.6816016  0.8324475  0.9154223 3.477861e-09  0.6021508  0.9348563

The `scatterplot` argument (when `TRUE`) additionally draws a full set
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

``` r
binary_data <- psych::lsat6
ordinal_data <- psych::bfi[, c("A1", "A2", "A3", "A4", "A5")]
```

``` r
result_tetrachoric <- report_choric_serial(x = binary_data, type = "tetrachoric")
```

![Heatmap of the tetrachoric correlations of the five LSAT items Q1 to
Q5, one triangle: all small and positive, from 0.07 to
0.23.](GLM_CORRELATION_files/figure-html/tetrachoric-1.png)

``` r
round(result_tetrachoric$rho, 2)
```

    ##      Q1   Q2   Q3   Q4   Q5
    ## Q1 1.00 0.17 0.23 0.11 0.07
    ## Q2 0.17 1.00 0.19 0.11 0.17
    ## Q3 0.23 0.19 1.00 0.19 0.11
    ## Q4 0.11 0.11 0.19 1.00 0.20
    ## Q5 0.07 0.17 0.11 0.20 1.00

``` r
round(stats::cor(binary_data), 2)
```

    ##      Q1   Q2   Q3   Q4   Q5
    ## Q1 1.00 0.07 0.10 0.04 0.02
    ## Q2 0.07 1.00 0.11 0.06 0.09
    ## Q3 0.10 0.11 1.00 0.11 0.05
    ## Q4 0.04 0.06 0.11 1.00 0.10
    ## Q5 0.02 0.09 0.05 0.10 1.00

``` r
result_polychoric <- report_choric_serial(x = ordinal_data, type = "polychoric")
```

![Heatmap of the polychoric correlations of the agreeableness items A1
to A5, one triangle: A1 correlates negatively with the others, -0.18 to
-0.41, and A2 to A5 positively with each other, 0.36 to
0.57.](GLM_CORRELATION_files/figure-html/polychoric-1.png)

``` r
round(result_polychoric$rho, 2)
```

    ##       A1    A2    A3    A4    A5
    ## A1  1.00 -0.41 -0.32 -0.18 -0.23
    ## A2 -0.41  1.00  0.56  0.39  0.45
    ## A3 -0.32  0.56  1.00  0.41  0.57
    ## A4 -0.18  0.39  0.41  1.00  0.36
    ## A5 -0.23  0.45  0.57  0.36  1.00

``` r
round(stats::cor(ordinal_data, use = "pairwise.complete.obs"), 2)
```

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

``` r
result_polyserial <- report_choric_serial(x = mtcars[, c("mpg", "hp", "wt")], y = mtcars[, c("cyl", "gear", "carb")], type = "polyserial")
```

![Heatmap of the polyserial correlations of mpg, hp and wt with cyl,
gear and carb, all nine cells: the strongest are those of cyl with mpg
(-0.98), hp (0.96) and wt
(0.90).](GLM_CORRELATION_files/figure-html/polyserial-1.png)

``` r
result_polyserial
```

    ##             mpg         hp         wt
    ## cyl  -0.9829243  0.9601846  0.9025680
    ## gear  0.5472949 -0.1432427 -0.6646682
    ## carb -0.6003962  0.8171430  0.4660035

``` r
result_biserial <- report_choric_serial(x = mtcars[, c("mpg", "hp", "wt")], y = mtcars[, c("am", "vs")], type = "biserial")
```

![Heatmap of the biserial correlations of mpg, hp and wt with am and vs,
all six cells: from -0.90 for hp and vs to 0.82 for mpg and
vs.](GLM_CORRELATION_files/figure-html/biserial-1.png)

``` r
result_biserial
```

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

## Formulas

x_i and y_i are the values of two variables in case i, and n is the
number of cases that have both. m is the number of correlations:
k(k-1)/2 for k variables. \alpha is `alpha` in `report_correlation` and
`sig.level` in `compute_power_r`. \Phi and \varphi are the standard
normal CDF and density, and \Phi^{-1} is the normal quantile function.
T\_{df} follows the t distribution with df degrees of freedom, and
t\_{q,\\df} is its q quantile.

### report_correlation

**`r_lower`**

Pearson’s r (Pearson, 1896) is under [Theoretical
Background](#pearson-spearman-and-kendall-correlation). Spearman’s \rho
is the same formula on the ranks of x and y, with ties averaged
(Spearman, 1904). Kendall’s \tau is \tau_b, which compares every pair of
cases i\<j and corrects for ties (Kendall, 1945):

\tau_b=\frac{\sum\_{i\<j}\operatorname{sign}(x_i-x_j)\\\operatorname{sign}(y_i-y_j)}{\sqrt{\sum\_{i\<j}\operatorname{sign}(x_i-x_j)^2}\sqrt{\sum\_{i\<j}\operatorname{sign}(y_i-y_j)^2}}

------------------------------------------------------------------------

**`r_squared_lower`, `se_lower`, `t_lower`**

r^2,\qquad se=\sqrt{\frac{1-r^2}{n-2}},\qquad
t=\frac{r}{se}=\frac{r\sqrt{n-2}}{\sqrt{1-r^2}}

------------------------------------------------------------------------

**`p_lower`**

p=2\\P\left(T\_{n-2}\ge\lvert t\rvert\right)

------------------------------------------------------------------------

**`p_lower_adjusted`**

With the m p values in order, p\_{(1)}\le\dots\le p\_{(m)}, the default
adjustment is that of Holm (1979):

p^{\text{adj}}\_{(i)}=\min\left\\1,\\ \max\_{j\le
i}\\(m-j+1)\\p\_{(j)}\right\\

`adjust` also takes the other methods of
[`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html), such as
`"bonferroni"`: \min\\1,\\m\\p\\.

------------------------------------------------------------------------

**`n_lower`**

n for each pair, or a single number when all pairs have the same n.

------------------------------------------------------------------------

**`ci`**

`lower` and `upper` are computed for Fisher’s z, which is close to
normal (Fisher, 1921), and turned back into correlations with \tanh:

z=\operatorname{atanh}(r)=\frac{1}{2}\ln\frac{1+r}{1-r},\qquad
SE_z=\frac{1}{\sqrt{n-3}}

\left\[\tanh\left(z-\Phi^{-1}(1-\alpha/2)\\SE_z\right),\\ \\
\tanh\left(z+\Phi^{-1}(1-\alpha/2)\\SE_z\right)\right\]

`lower.adj` and `upper.adj` use \alpha/R in place of \alpha. With Holm,
R is the rank of \lvert z\rvert among the m correlations, from 1 for the
smallest to m for the largest. With any other `adjust`, even `"none"`,
R=m (Bonferroni).

------------------------------------------------------------------------

`se_lower`, `t_lower`, `p_lower` and `ci` use these formulas for every
`method`. For Pearson’s r they give the test and the interval of
[`stats::cor.test()`](https://rdrr.io/r/stats/cor.test.html), and for
Spearman’s \rho they are an approximation. They do not hold for
Kendall’s \tau: for `mpg` and `qsec` of `mtcars` the p value is .079,
but `cor.test(method = "kendall")` gives .012.

### compute_power_r

**`power`**

The power is an approximation on the scale of Fisher’s z (Cohen, 1988).
r^\* and the critical value t_c depend on `alternative`, and r_c is the
smallest correlation that is significant with n observations:

r^\*=\begin{cases}\lvert r\rvert & \text{two.sided}\\ r &
\text{greater}\\ -r & \text{less}\end{cases}\qquad\quad
t_c=\begin{cases}t\_{1-\alpha/2,\\n-2} & \text{two.sided}\\
t\_{1-\alpha,\\n-2} & \text{greater, less}\end{cases}

r_c=\sqrt{\frac{t_c^2}{t_c^2+n-2}},\qquad
z_c=\operatorname{atanh}(r_c),\qquad
z_r=\operatorname{atanh}(r^\*)+\frac{r^\*}{2(n-1)}

\text{power}=\begin{cases}\Phi\left((z_r-z_c)\sqrt{n-3}\right)+\Phi\left((-z_r-z_c)\sqrt{n-3}\right)
& \text{two.sided}\\ \Phi\left((z_r-z_c)\sqrt{n-3}\right) &
\text{greater, less}\end{cases}

The last term of z_r corrects the bias of z. Cohen (1988) adds it to z_c
too; [`pwr::pwr.r.test`](https://rdrr.io/pkg/pwr/man/pwr.r.test.html)
does not. The column `p` of `power_table` is \alpha, not a p value.

### compute_power_r_matrix

The same power, for four summaries of the correlations r\_{ij} of the
matrix (i\<j):

\min\lvert r\_{ij}\rvert,\qquad\max\lvert
r\_{ij}\rvert,\qquad\frac{1}{m}\sum\_{i\<j}\lvert
r\_{ij}\rvert,\qquad\operatorname{median}\lvert r\_{ij}\rvert

### report_choric_serial

A discrete variable is taken as a normal variable that was cut into
categories at the thresholds \tau_a. With P_a the proportion of answers
in category a or a lower one:

\tau_a=\Phi^{-1}(P_a)

------------------------------------------------------------------------

**`tetrachoric`, `polychoric`**

The thresholds (`tau`) come first, and then the correlation (`rho`) that
makes the observed table most likely (Olsson, 1979). n\_{ab} is the
number of cases in category a of x and b of y, \pi\_{ab} is the
probability of that cell, and \Phi_2 is the CDF of two standard normal
variables with correlation \rho:

\hat{\rho}=\underset{\rho}{\operatorname{arg\\max}}\\ \sum_a\sum_b
n\_{ab}\ln\pi\_{ab}(\rho)

\pi\_{ab}(\rho)=\Phi_2(\tau^x_a,\tau^y_b)-\Phi_2(\tau^x\_{a-1},\tau^y_b)-\Phi_2(\tau^x_a,\tau^y\_{b-1})+\Phi_2(\tau^x\_{a-1},\tau^y\_{b-1})

The lowest category starts at -\infty and the highest ends at \infty.
The tetrachoric correlation (Pearson, 1900) is the case of two
categories in each variable, and an empty cell of its table counts as
0.5 cases. A matrix that is not positive definite is smoothed.

------------------------------------------------------------------------

**`biserial`** (Pearson, 1909)

r\_{bis}=\frac{\bar{x}\_1-\bar{x}\_0}{s_x}\cdot\frac{p\\(1-p)}{\varphi\left(\Phi^{-1}(p)\right)}

\bar{x}\_1 and \bar{x}\_0 are the means of x for the higher and the
lower value of y, p is the proportion of cases with the higher value,
and s_x is the standard deviation of x.

------------------------------------------------------------------------

**`polyserial`** (Olsson et al., 1982)

r\_{ps}=r\\\frac{\sigma_y}{\sum_b\varphi(\tau_b)},\qquad\sigma_y=\sqrt{\frac{1}{n}\sum_i(y_i-\bar{y})^2}

r is Pearson’s correlation of x with the scores of y. b runs over the
whole numbers from the lowest score of y to one below its highest, even
if no case has them: 4, 5, 6 and 7 for `cyl`.

A biserial or polyserial correlation beyond 1 or -1 is set to 1 or -1.

------------------------------------------------------------------------

## Conclusion

`plot_corrplot` gives a quick visual read of a correlation matrix;
`compute_power_r`/`compute_power_r_matrix` tell you whether your sample
size is adequate to detect the correlations you care about;
`report_correlation` produces a full, publication-ready correlation
table with multiple-comparison-adjusted significance; and
`report_choric_serial` extends correlation analysis to dichotomous and
ordinal variables via their appropriate latent-variable estimators.

## References

Cohen, J. (1988). *Statistical power analysis for the behavioral
sciences* (2nd ed.). Lawrence Erlbaum Associates.

Fisher, R. A. (1921). On the “probable error” of a coefficient of
correlation deduced from a small sample. *Metron, 1*, 3–32.
<https://hdl.handle.net/2440/15169>

Holm, S. (1979). A simple sequentially rejective multiple test
procedure. *Scandinavian Journal of Statistics, 6*(2), 65–70.
<https://www.jstor.org/stable/4615733>

Kendall, M. G. (1945). The treatment of ties in ranking problems.
*Biometrika, 33*(3), 239–251. <https://doi.org/10.1093/biomet/33.3.239>

Olsson, U. (1979). Maximum likelihood estimation of the polychoric
correlation coefficient. *Psychometrika, 44*(4), 443–460.
<https://doi.org/10.1007/BF02296207>

Olsson, U., Drasgow, F., & Dorans, N. J. (1982). The polyserial
correlation coefficient. *Psychometrika, 47*(3), 337–347.
<https://doi.org/10.1007/BF02294164>

Pearson, K. (1896). Mathematical contributions to the theory of
evolution. III. Regression, heredity, and panmixia. *Philosophical
Transactions of the Royal Society of London. Series A, 187*, 253–318.
<https://doi.org/10.1098/rsta.1896.0007>

Pearson, K. (1900). Mathematical contributions to the theory of
evolution. VII. On the correlation of characters not quantitatively
measurable. *Philosophical Transactions of the Royal Society of London.
Series A, 195*(262–273), 1–47. <https://doi.org/10.1098/rsta.1900.0022>

Pearson, K. (1909). On a new method of determining correlation between a
measured character A, and a character B, of which only the percentage of
cases wherein B exceeds (or falls short of) a given intensity is
recorded for each grade of A. *Biometrika, 7*(1–2), 96–105.
<https://doi.org/10.1093/biomet/7.1-2.96>

Spearman, C. (1904). The proof and measurement of association between
two things. *The American Journal of Psychology, 15*(1), 72–101.
<https://doi.org/10.2307/1412159>

------------------------------------------------------------------------

*Rendered with R 4.6.2*
