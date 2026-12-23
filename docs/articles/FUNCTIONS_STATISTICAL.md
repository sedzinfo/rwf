# Basic statistical functions

## Description

This shows the output of basic statistical functions from the package
rwf. The functions compute multiple-comparison alpha adjustments
(Bonferroni and Šidák), standard scores (z, T, sten, stanine,
percentiles and others), the correlation corrected for measurement
error, skewness, kurtosis, the standard error of the mean, and the
margin of error of a confidence interval. Each section gives the formula
the function uses and checks the result against an established
implementation.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/FUNCTIONS_STATISTICAL.R)

## Notation

x_1,\dots,x_n are the non-missing values of the input vector;
\bar{x}=\frac{1}{n}\sum\_{i=1}^{n}x_i is their mean and
s=\sqrt{\frac{1}{n-1}\sum\_{i=1}^{n}(x_i-\bar{x})^2} their sample
standard deviation. \Phi is the standard normal cumulative distribution
function and z_q=\Phi^{-1}(q) its q quantile.
\operatorname{round}(\cdot) rounds to the nearest integer (R rounds
halves to the even integer) and
\operatorname{clip}\_{\[a,b\]}(y)=\min\\\max\\y,a\\,b\\ limits y to the
range \[a,b\].

## compute_adjustment

Returns the per-test alpha that keeps the family-wise error rate at
\alpha across k tests.

\alpha\_{\text{Bonferroni}}=\frac{\alpha}{k}

\alpha\_{\text{Šidák}}=1-(1-\alpha)^{1/k}

Bonferroni (Dunn, 1961) holds for any dependence between the tests;
Šidák (Šidák, 1967) assumes independent tests and is slightly less
strict.

[`compute_adjustment`](https://sedzinfo.github.io/rwf/reference/compute_adjustment.md)`(``a ``=`` ``0.05``, ntests ``=`` ``10``)`

    ## $sidak
    ## [1] 0.005116197
    ## 
    ## $bonferroni
    ## [1] 0.005

Comparing a p value with \alpha/k is the same as comparing k\\p with
\alpha, which is what
[`stats::p.adjust`](https://rdrr.io/r/stats/p.adjust.html) returns:

`p`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.001``, ``0.004``, ``0.02``, ``0.3``)`` ``adjustment`` ``<-`` `[`compute_adjustment`](https://sedzinfo.github.io/rwf/reference/compute_adjustment.md)`(``a ``=`` ``0.05``, ntests ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``p``)``)`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``p``,`` `` significant_rwf ``=`` ``p`` ``<`` ``adjustment``$``bonferroni``,`` `` significant_p_adjust ``=`` ``stats``::`[`p.adjust`](https://rdrr.io/r/stats/p.adjust.html)`(``p``, method ``=`` ``"bonferroni"``)`` ``<`` ``0.05``)`

    ##       p significant_rwf significant_p_adjust
    ## 1 0.001            TRUE                 TRUE
    ## 2 0.004            TRUE                 TRUE
    ## 3 0.020           FALSE                FALSE
    ## 4 0.300           FALSE                FALSE

## compute_standard

Transforms a vector into standard scores. With `input = "non_standard"`
(default) the z-scores are computed from the data; with
`input = "standard"` the input is taken to be z-scores already, z_i=x_i.

| `type` | Formula |
|----|----|
| `"z"` | z_i=\dfrac{x_i-\bar{x}}{s} |
| `"uz"` | x_i\\\sigma+\mu (converts z-scores back to raw scores with the supplied `mean` \mu and `sd` \sigma) |
| `"t"` | T_i=10\\z_i+50 |
| `"sten"` | \operatorname{clip}\_{\[1,10\]}\left(\operatorname{round}(2\\z_i+5.5)\right) |
| `"stanine"` | \operatorname{round}\left(\operatorname{clip}\_{\[1,9\]}(2\\z_i+5)\right) |
| `"center"` | x_i-\bar{x} |
| `"center_reversed"` | \bar{x}-x_i |
| `"percent"` | 100\\\dfrac{x_i}{\max_j x_j} |
| `"percentile"` | 100\\\Phi(z_i) |
| `"scale_zero_one"` | \dfrac{x_i-\min_j x_j}{\max_j x_j-\min_j x_j} |
| `"normal_density"` | f(x_i)=\dfrac{1}{\sigma\sqrt{2\pi}}\exp\left(-\dfrac{1}{2}\left(\dfrac{x_i-\mu}{\sigma}\right)^2\right) |
| `"cumulative_density"` | C_i=\sum\_{j=1}^{i}x_j (running sum of the input) |
| `"all"` | data frame with `z`, `sten`, `t`, `stanine`, `percent`, `percentile` and `scale_0_1`, sorted by `z` |

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`` ``vector`` ``<-`` `[`round`](https://rdrr.io/r/base/Round.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10``, mean ``=`` ``100``, sd ``=`` ``15``)``)`` `[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``vector``, type ``=`` ``"all"``)`

    ##    score           z sten        t stanine   percent percentile  scale_0_1
    ## 3     87 -1.27791413    3 37.22086       2  70.16129   10.06399 0.00000000
    ## 6     88 -1.19271985    3 38.07280       3  70.96774   11.64896 0.02702703
    ## 1     91 -0.93713703    4 40.62863       3  73.38710   17.43440 0.10810811
    ## 10    95 -0.59635993    4 44.03640       4  76.61290   27.54674 0.21621622
    ## 2    103  0.08519428    6 50.85194       5  83.06452   53.39465 0.43243243
    ## 5    105  0.25558283    6 52.55583       6  84.67742   60.08635 0.48648649
    ## 7    107  0.42597138    6 54.25971       6  86.29032   66.49356 0.54054054
    ## 9    109  0.59635993    7 55.96360       6  87.90323   72.45326 0.59459459
    ## 8    111  0.76674848    7 57.66748       7  89.51613   77.83845 0.64864865
    ## 4    124  1.87427405    9 68.74274       9 100.00000   96.95537 1.00000000

The z-scores match [`scale()`](https://rdrr.io/r/base/scale.html), and
the T-scores and percentiles follow directly from them:

`z`` ``<-`` `[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``vector``, type ``=`` ``"z"``)`` `[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``z``, `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(``vector``)``)``)`

    ## [1] TRUE

[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``vector``, type ``=`` ``"t"``)``, ``10`` ``*`` ``z`` ``+`` ``50``)`

    ## [1] TRUE

[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``vector``, type ``=`` ``"percentile"``)``, ``100`` ``*`` `[`pnorm`](https://rdrr.io/r/stats/Normal.html)`(``z``)``)`

    ## [1] TRUE

[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``vector``, type ``=`` ``"scale_zero_one"``)``,`` `` ``(``vector`` ``-`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``vector``)``)`` ``/`` ``(`[`max`](https://rdrr.io/r/base/Extremes.html)`(``vector``)`` ``-`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``vector``)``)``)`

    ## [1] TRUE

`"uz"` reverses the transformation when it is given the original mean
and standard deviation:

[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``z``, mean ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``vector``)``, sd ``=`` `[`sd`](https://rdrr.io/r/stats/sd.html)`(``vector``)``, type ``=`` ``"uz"``)``, ``vector``)`

    ## [1] TRUE

`"normal_density"` evaluates the density at each value and
`"cumulative_density"` adds the values up in order. Multiplied by the
grid step \Delta x, the running sum of the density approximates the
cumulative distribution function, \Phi(x_i)\approx\sum\_{j\le
i}f(x_j)\\\Delta x:

`grid`` ``<-`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``-``4``, ``4``, ``0.01``)`` ``density`` ``<-`` `[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``grid``, mean ``=`` ``0``, sd ``=`` ``1``, type ``=`` ``"normal_density"``)`` ``cumulative`` ``<-`` `[`compute_standard`](https://sedzinfo.github.io/rwf/reference/compute_standard.md)`(``density``, type ``=`` ``"cumulative_density"``)`` `[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``)`` `[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grid``, ``density``, type ``=`` ``"l"``, xlab ``=`` ``"x"``, ylab ``=`` ``"density"``, main ``=`` ``"normal_density"``)`` `[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grid``, ``cumulative`` ``*`` ``0.01``, type ``=`` ``"l"``, xlab ``=`` ``"x"``, ylab ``=`` ``"cumulative"``, main ``=`` ``"cumulative_density x step"``)`

![Two line plots over x from -4 to 4: the bell-shaped standard normal
density, peaking at 0.4 at x = 0, and the S-shaped cumulative curve that
rises from 0 to
1.](FUNCTIONS_STATISTICAL_files/figure-html/compute_standard_density-1.png)

## compute_disattenuation

Corrects the correlation between two variables for measurement error
(Spearman, 1904). Each observed score is a true score plus error,
X=T_X+E_X and Y=T_Y+E_Y.

r\_{XY}=\frac{\operatorname{cov}(X,Y)}{\sqrt{\operatorname{var}(X)\operatorname{var}(Y)}}

R_X=\frac{\operatorname{var}(T_X)}{\operatorname{var}(T_X)+\operatorname{var}(E_X)},\qquad
R_Y=\frac{\operatorname{var}(T_Y)}{\operatorname{var}(T_Y)+\operatorname{var}(E_Y)}

\hat{\rho}\_{T_XT_Y}=\frac{r\_{XY}}{\sqrt{R_X\\R_Y}}

r\_{XY} is the observed correlation, R_X and R_Y are the reliabilities
(true-score variance over total variance) and \hat{\rho}\_{T_XT_Y} is
the estimated correlation between the true scores.

Two true scores with a correlation of 0.6 are measured with error. The
observed correlation is lower than 0.6; the corrected one recovers it:

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`` ``n`` ``<-`` ``10000`` ``true_scores`` ``<-`` ``MASS``::`[`mvrnorm`](https://rdrr.io/pkg/MASS/man/mvrnorm.html)`(``n``, mu ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``0``)``, Sigma ``=`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``0.6``, ``0.6``, ``1``)``, ``2``)``)`` ``error1`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n``, sd ``=`` ``0.7``)`` ``error2`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n``, sd ``=`` ``0.5``)`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``true ``=`` `[`cor`](https://rdrr.io/r/stats/cor.html)`(``true_scores``[``, ``1``]``, ``true_scores``[``, ``2``]``)``,`` `` observed ``=`` `[`cor`](https://rdrr.io/r/stats/cor.html)`(``true_scores``[``, ``1``]`` ``+`` ``error1``, ``true_scores``[``, ``2``]`` ``+`` ``error2``)``,`` `` corrected ``=`` `[`compute_disattenuation`](https://sedzinfo.github.io/rwf/reference/compute_disattenuation.md)`(``true_scores``[``, ``1``]``, ``error1``, ``true_scores``[``, ``2``]``, ``error2``)``)`

    ##        true  observed corrected
    ## 1 0.6136158 0.4502427 0.6133957

## compute_skewness

Sample skewness b_1, the version used by MINITAB and BMDP (Joanes &
Gill, 1998). With m_k=\frac{1}{n}\sum\_{i=1}^{n}(x_i-\bar{x})^k the k-th
sample central moment:

g_1=\frac{m_3}{m_2^{3/2}}=\frac{\sqrt{n}\sum\_{i=1}^{n}(x_i-\bar{x})^3}{\left(\sum\_{i=1}^{n}(x_i-\bar{x})^2\right)^{3/2}}

b_1=\frac{m_3}{s^3}=g_1\left(\frac{n-1}{n}\right)^{3/2}

0 means a symmetric distribution; positive values mean a longer right
tail and negative values a longer left tail. The result matches
`e1071::skewness(type = 3)`:

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`` ``vector`` ``<-`` `[`rexp`](https://rdrr.io/r/stats/Exponential.html)`(``1000``)`` `[`compute_skewness`](https://sedzinfo.github.io/rwf/reference/compute_skewness.md)`(``vector``)`

    ## [1] 1.860835

`e1071``::`[`skewness`](https://rdrr.io/pkg/e1071/man/skewness.html)`(``vector``, type ``=`` ``3``)`

    ## [1] 1.860835

## compute_kurtosis

Sample excess kurtosis b_2, the version used by MINITAB and BMDP (Joanes
& Gill, 1998):

g_2+3=\frac{m_4}{m_2^{2}}=\frac{n\sum\_{i=1}^{n}(x_i-\bar{x})^4}{\left(\sum\_{i=1}^{n}(x_i-\bar{x})^2\right)^{2}}

b_2=\frac{m_4}{s^4}-3=(g_2+3)\left(\frac{n-1}{n}\right)^{2}-3

0 means tails like a normal distribution; positive values mean heavier
tails (leptokurtic) and negative values lighter tails (platykurtic). The
result matches `e1071::kurtosis(type = 3)`:

[`compute_kurtosis`](https://sedzinfo.github.io/rwf/reference/compute_kurtosis.md)`(``vector``)`

    ## [1] 4.615755

`e1071``::`[`kurtosis`](https://rdrr.io/pkg/e1071/man/kurtosis.html)`(``vector``, type ``=`` ``3``)`

    ## [1] 4.615755

## compute_standard_error

Standard error of the mean:

SE\_{\bar{x}}=\frac{s}{\sqrt{n}}=\sqrt{\frac{s^2}{n}}

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`` ``vector`` ``<-`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``1000``, mean ``=`` ``100``, sd ``=`` ``15``)`` `[`compute_standard_error`](https://sedzinfo.github.io/rwf/reference/compute_standard_error.md)`(``vector``)`

    ## [1] 0.4909037

`psych``::`[`describe`](https://rdrr.io/pkg/psych/man/describe.html)`(``vector``)``$``se`

    ## [1] 0.4909037

## compute_confidence_interval

Margin of error of a 95% confidence interval for the mean, based on the
normal distribution:

ME=z\_{0.975}\\\frac{s}{\sqrt{n}}\approx1.96\\\frac{s}{\sqrt{n}}

The function returns the margin of error, not the interval itself; the
interval is \bar{x}\pm ME. For large samples it is close to the interval
from `t.test`, which uses t\_{0.975,\\n-1} instead of z\_{0.975}:

`margin`` ``<-`` `[`compute_confidence_interval`](https://sedzinfo.github.io/rwf/reference/compute_confidence_interval.md)`(``vector``)`` ``margin`

    ## [1] 0.9621535

[`mean`](https://rdrr.io/r/base/mean.html)`(``vector``)`` ``+`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``1``, ``1``)`` ``*`` ``margin`

    ## [1]  98.86312 100.78743

[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`t.test`](https://rdrr.io/r/stats/t.test.html)`(``vector``)``$``conf.int``)`

    ## [1]  98.86196 100.78860

## References

Dunn, O. J. (1961). Multiple comparisons among means. *Journal of the
American Statistical Association, 56*(293), 52–64.
<https://doi.org/10.1080/01621459.1961.10482090>

Joanes, D. N., & Gill, C. A. (1998). Comparing measures of sample
skewness and kurtosis. *Journal of the Royal Statistical Society: Series
D (The Statistician), 47*(1), 183–189.
<https://doi.org/10.1111/1467-9884.00122>

Šidák, Z. (1967). Rectangular confidence regions for the means of
multivariate normal distributions. *Journal of the American Statistical
Association, 62*(318), 626–633.
<https://doi.org/10.1080/01621459.1967.10482935>

Spearman, C. (1904). The proof and measurement of association between
two things. *The American Journal of Psychology, 15*(1), 72–101.
<https://doi.org/10.2307/1412159>
