# Checking normality and outliers

## Description

This shows the output of functions from the package rwf for checking the
normality assumption and finding outliers. The functions draw normality
diagnostic plots (histogram, density, boxplot, Q-Q plot), run a battery
of seven normality tests, flag outliers with three detection rules,
report the percentage of extreme z-scores, and replace outliers with
missing values. Each section gives the formulas the function uses.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/EXPLORE_ASSUMPTIONS.R)

## Data

Three simulated variables with 300 cases each: one normal, one
right-skewed (exponential) and one with heavy tails (t distribution with
3 degrees of freedom). Five missing values are added to the normal
variable.

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`` ``df`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``normal ``=`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``300``, mean ``=`` ``50``, sd ``=`` ``10``)``,`` `` skewed ``=`` `[`rexp`](https://rdrr.io/r/stats/Exponential.html)`(``300``, rate ``=`` ``0.1``)``,`` `` heavy_tails ``=`` ``50`` ``+`` ``10`` ``*`` `[`rt`](https://rdrr.io/r/stats/TDist.html)`(``300``, df ``=`` ``3``)``)`` ``df``$``normal``[`[`sample`](https://rdrr.io/r/base/sample.html)`(``300``, ``5``)``]`` ``<-`` ``NA`` `[`head`](https://rdrr.io/r/utils/head.html)`(``df``)`

    ##     normal     skewed heavy_tails
    ## 1       NA  6.2850350    33.31939
    ## 2 51.83643  1.0222607    43.23947
    ## 3 41.64371  2.4303513    27.45275
    ## 4 65.95281  0.7392298    56.85755
    ## 5 53.29508 10.7779558    54.86836
    ## 6 41.79532  0.6612121    43.73194

## Notation

x_1,\dots,x_n are the non-missing values of a variable and
x\_{(1)}\le\dots\le x\_{(n)} the same values sorted. \bar{x} is the
mean, s the sample standard deviation, M the median and
z_i=(x_i-\bar{x})/s the z-scores. Q_p is the p quantile (R’s default,
type 7), Q_1=Q\_{0.25}, Q_3=Q\_{0.75} and IQR=Q_3-Q_1. \Phi and \varphi
are the standard normal distribution and density functions and \Phi^{-1}
the normal quantile function.
F_n(x)=\frac{1}{n}\sum\_{i=1}^{n}\mathbf{1}\[x_i\le x\] is the empirical
distribution function.

## plot_normality_diagnostics

Draws four base-graphics panels for each numeric variable: histogram,
density, boxplot and Q-Q plot. Variables with 2 or fewer values or zero
variance are skipped. With `file`, the panels are also saved to a PDF.

**Histogram.** With the default `breaks = "Sturges"` the number of
classes is (Sturges, 1926):

k=\left\lceil\log_2 n+1\right\rceil

**Density.** A Gaussian kernel density estimate with Silverman’s
rule-of-thumb bandwidth (Silverman, 1986):

\hat{f}(x)=\frac{1}{nh}\sum\_{i=1}^{n}\varphi\left(\frac{x-x_i}{h}\right),\qquad
h=0.9\min\left\\s,\\ \frac{IQR}{1.34}\right\\n^{-1/5}

**Boxplot.** The box runs from the lower hinge H_L to the upper hinge
H_U (Tukey’s hinges, close to Q_1 and Q_3) with a line at the median;
the whiskers reach the most extreme values inside the fences and values
outside are drawn as points (Tukey, 1977):

\left\[H_L-1.5\\(H_U-H_L),\\ \\ H_U+1.5\\(H_U-H_L)\right\]

**Q-Q plot.** Each sorted value is plotted against the normal quantile
of its plotting position (Wilk & Gnanadesikan, 1968), and the reference
line passes through the first and third quartiles:

\left(\Phi^{-1}(p_i),\\ x\_{(i)}\right),\qquad
p_i=\frac{i-a}{n+1-2a},\qquad a=\begin{cases}3/8 & n\le10\\ 1/2 &
n\>10\end{cases}

\text{slope}=\frac{Q_3-Q_1}{\Phi^{-1}(0.75)-\Phi^{-1}(0.25)},\qquad
\text{intercept}=Q_1-\text{slope}\cdot\Phi^{-1}(0.25)

Points close to the line mean the data are close to normal; a curve
means skew and an S shape means heavier or lighter tails than normal.

[`plot_normality_diagnostics`](https://sedzinfo.github.io/rwf/reference/plot_normality_diagnostics.md)`(``df ``=`` ``df``, title ``=`` ``"Simulated data"``)`

![Four panels for the normal variable: a bell-shaped histogram and
density curve, a boxplot with one low and one high outlier, and Q-Q
points that follow the reference
line.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_normality_diagnostics-1.png)![Four
panels for the skewed variable: the histogram and density peak near 0
with a long right tail, the boxplot has many high outliers, and the Q-Q
points curve above the line at the
top.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_normality_diagnostics-2.png)![Four
panels for the heavy-tailed variable: a narrow peaked histogram and
density, a boxplot with outliers on both sides, and Q-Q points in an S
shape around the
line.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_normality_diagnostics-3.png)

## plot_histogram

One `ggplot2` histogram per numeric variable, with the number of
observations, mean, SD and median in the caption. `bins` equal-width
bins cover the range of the data; `ggplot2` centers the first and last
bins on the minimum and maximum, so the bin width is:

w=\frac{x\_{(n)}-x\_{(1)}}{\text{bins}-1}

[`invisible`](https://rdrr.io/r/base/invisible.html)`(`[`plot_multiplot`](https://sedzinfo.github.io/rwf/reference/plot_multiplot.md)`(``plotlist ``=`` `[`plot_histogram`](https://sedzinfo.github.io/rwf/reference/plot_histogram.md)`(``df ``=`` ``df``, bins ``=`` ``30``)``, cols ``=`` ``3``)``)`

![Histogram of the normal variable: roughly bell-shaped around 50, from
about 20 to
77.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_histogram-1.png)![Histogram
of the skewed variable: most values lie below 20, with a long right tail
up to about
66.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_histogram-2.png)![Histogram
of the heavy-tailed variable: peaked around 50, with a few values far
out on both sides, from about 5 to
112.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_histogram-3.png)![The
three histograms side by side: normal, skewed and
heavy_tails.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_histogram-4.png)

`xlims` fixes the x-axis range, `fill` and `color` set the bar colors:

[`plot_histogram`](https://sedzinfo.github.io/rwf/reference/plot_histogram.md)`(``df ``=`` ``df``$``skewed``, bins ``=`` ``20``, xlims ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``60``)``, fill ``=`` ``"steelblue"``, color ``=`` ``"white"``)``[[``1``]``]`

![Histogram of the skewed variable with 20 steel blue bars with white
borders, on an x axis from 0 to 60: most values lie below
20.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_histogram_options-1.png)![Histogram
of the skewed variable with 20 steel blue bars with white borders, on an
x axis from 0 to 60: most values lie below
20.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_histogram_options-2.png)

## plot_qq

One `ggplot2` Q-Q plot per numeric variable, with the same plotting
positions p_i and quartile reference line as in
[plot_normality_diagnostics](#plot_normality_diagnostics).

[`invisible`](https://rdrr.io/r/base/invisible.html)`(`[`plot_multiplot`](https://sedzinfo.github.io/rwf/reference/plot_multiplot.md)`(``plotlist ``=`` `[`plot_qq`](https://sedzinfo.github.io/rwf/reference/plot_qq.md)`(``df ``=`` ``df``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"skewed"``, ``"heavy_tails"``)``]``)``, cols ``=`` ``2``)``)`

![Normal Q-Q plot of the skewed variable: the points curve away above
the reference line at the right
end.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_qq-1.png)![Normal Q-Q
plot of the heavy-tailed variable: an S shape, with points below the
line on the left and above it on the
right.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_qq-2.png)![The two
Q-Q plots side by side: skewed and
heavy_tails.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_qq-3.png)

The right-skewed variable bends away from the line at the top; the
heavy-tailed variable forms an S shape, with points below the line on
the left and above it on the right.

## plot_boxplot

All numeric variables as side-by-side boxplots on one plot. `ggplot2`
draws the box from Q_1 to Q_3 with a line at M; whiskers reach the most
extreme values inside the fences and values outside are drawn as points:

\left\[Q_1-1.5\\IQR,\\ \\ Q_3+1.5\\IQR\right\]

[`plot_boxplot`](https://sedzinfo.github.io/rwf/reference/plot_boxplot.md)`(``df ``=`` ``df``, title ``=`` ``"Simulated data"``)`

![Horizontal boxplots of normal, skewed and heavy_tails on one axis from
0 to about 110: skewed lies low with many high outliers, and heavy_tails
has outliers on both
sides.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_boxplot-1.png)

## report_normality_tests

Runs seven normality tests on each variable. All of them test whether
the data come from some normal distribution, with the mean and SD
estimated from the data. Each variable is first converted to z-scores,
and variables with fewer than 8 or more than 4999 values are skipped.
Small p values mean the data deviate from normality; with large samples
even small, unimportant deviations give small p values.

[`report_normality_tests`](https://sedzinfo.github.io/rwf/reference/report_normality_tests.md)`(``df ``=`` ``df``)`

    ## [1] "##################################################"
    ## [1] "NORMALITY TESTS"
    ## [1] "##################################################"
    ## [1] ""
    ## [1] "#########################"
    ##       variable   n    statistic df            p                                         method alternative n.classes
    ## 1       normal 295 9.972825e-01 NA 9.060430e-01                    Shapiro-Wilk normality test        <NA>        NA
    ## 2       normal 295 2.718761e-01 NA 6.691560e-01                Anderson-Darling normality test        <NA>        NA
    ## 3       normal 295 5.050757e-02 NA 5.023404e-01                Cramer-von Mises normality test        <NA>        NA
    ## 4       normal 295 9.976499e-01 NA 9.079017e-01                 Shapiro-Francia normality test        <NA>        NA
    ## 5       normal 295 1.472553e-01  2 9.290176e-01                        Robust Jarque Bera Test        <NA>        NA
    ## 6       normal 295 4.067779e-02 NA 2.755917e-01 Lilliefors (Kolmogorov-Smirnov) normality test        <NA>        NA
    ## 7       normal 295 4.067779e-02 NA 7.134580e-01  Asymptotic one-sample Kolmogorov-Smirnov test   two-sided        NA
    ## 8       normal 295 1.530508e+01 17 5.735170e-01              Pearson chi-square normality test        <NA>        20
    ## 9       skewed 300 7.899850e-01 NA 2.287367e-19                    Shapiro-Wilk normality test        <NA>        NA
    ## 10      skewed 300 1.589933e+01 NA 3.700000e-24                Anderson-Darling normality test        <NA>        NA
    ## 11      skewed 300 2.660485e+00 NA 7.370000e-10                Cramer-von Mises normality test        <NA>        NA
    ## 12      skewed 300 7.886278e-01 NA 7.775158e-17                 Shapiro-Francia normality test        <NA>        NA
    ## 13      skewed 300 1.530339e+03  2 0.000000e+00                        Robust Jarque Bera Test        <NA>        NA
    ## 14      skewed 300 1.749833e-01 NA 6.644600e-25 Lilliefors (Kolmogorov-Smirnov) normality test        <NA>        NA
    ## 15      skewed 300 1.749833e-01 NA 2.100843e-08  Asymptotic one-sample Kolmogorov-Smirnov test   two-sided        NA
    ## 16      skewed 300 1.869333e+02 17 1.192809e-30              Pearson chi-square normality test        <NA>        20
    ## 17 heavy_tails 300 9.740061e-01 NA 2.937593e-05                    Shapiro-Wilk normality test        <NA>        NA
    ## 18 heavy_tails 300 1.994873e+00 NA 4.321204e-05                Anderson-Darling normality test        <NA>        NA
    ## 19 heavy_tails 300 3.432478e-01 NA 1.067328e-04                Cramer-von Mises normality test        <NA>        NA
    ## 20 heavy_tails 300 9.711620e-01 NA 2.863242e-05                 Shapiro-Francia normality test        <NA>        NA
    ## 21 heavy_tails 300 8.216889e+01  2 1.436324e-18                        Robust Jarque Bera Test        <NA>        NA
    ## 22 heavy_tails 300 7.338292e-02 NA 5.103346e-04 Lilliefors (Kolmogorov-Smirnov) normality test        <NA>        NA
    ## 23 heavy_tails 300 7.338292e-02 NA 7.902856e-02  Asymptotic one-sample Kolmogorov-Smirnov test   two-sided        NA
    ## 24 heavy_tails 300 3.453333e+01 17 7.160032e-03              Pearson chi-square normality test        <NA>        20
    ##                                                                                                            instruction
    ## 1                                                      Shapiro-Wilk Composite null hypothesis: any normal distribution
    ## 2                                                  Anderson-Darling Composite null hypothesis: any normal distribution
    ## 3                                                  Cramer-von-Mises Composite null hypothesis: any normal distribution
    ## 4                                                   Shapiro-Francia Composite null hypothesis: any normal distribution
    ## 5                                                       Jarque-Bera Composite null hypothesis: any normal distribution
    ## 6                                                        Lilliefors Composite null hypothesis: any normal distribution
    ## 7                                        Kolmogorov-Smirnov Exact null hypothesis: fully specified normal distribution
    ## 8  Pearson X2 Tests weaker null hypothesis: any distribution with the same probabilities for the given class intervals
    ## 9                                                      Shapiro-Wilk Composite null hypothesis: any normal distribution
    ## 10                                                 Anderson-Darling Composite null hypothesis: any normal distribution
    ## 11                                                 Cramer-von-Mises Composite null hypothesis: any normal distribution
    ## 12                                                  Shapiro-Francia Composite null hypothesis: any normal distribution
    ## 13                                                      Jarque-Bera Composite null hypothesis: any normal distribution
    ## 14                                                       Lilliefors Composite null hypothesis: any normal distribution
    ## 15                                       Kolmogorov-Smirnov Exact null hypothesis: fully specified normal distribution
    ## 16 Pearson X2 Tests weaker null hypothesis: any distribution with the same probabilities for the given class intervals
    ## 17                                                     Shapiro-Wilk Composite null hypothesis: any normal distribution
    ## 18                                                 Anderson-Darling Composite null hypothesis: any normal distribution
    ## 19                                                 Cramer-von-Mises Composite null hypothesis: any normal distribution
    ## 20                                                  Shapiro-Francia Composite null hypothesis: any normal distribution
    ## 21                                                      Jarque-Bera Composite null hypothesis: any normal distribution
    ## 22                                                       Lilliefors Composite null hypothesis: any normal distribution
    ## 23                                       Kolmogorov-Smirnov Exact null hypothesis: fully specified normal distribution
    ## 24 Pearson X2 Tests weaker null hypothesis: any distribution with the same probabilities for the given class intervals
    ## NULL

**Shapiro-Wilk** (Shapiro & Wilk, 1965). The weights a_i come from the
expected values of normal order statistics; R computes W and its p value
with Royston’s (1995) approximation:

W=\frac{\left(\sum\_{i=1}^{n}a_i\\x\_{(i)}\right)^2}{\sum\_{i=1}^{n}(x_i-\bar{x})^2}

**Anderson-Darling** (Anderson & Darling, 1952). A weighted distance
between the empirical distribution and the normal distribution, which
gives more weight to the tails:

A^2=-n-\frac{1}{n}\sum\_{i=1}^{n}(2i-1)\left\[\ln\Phi\left(z\_{(i)}\right)+\ln\left(1-\Phi\left(z\_{(n+1-i)}\right)\right)\right\]

The p value uses the modified statistic
A^2\left(1+\frac{0.75}{n}+\frac{2.25}{n^2}\right), which allows for the
estimated mean and SD (Stephens, 1986).

**Cramér-von Mises** (Stephens, 1974). The p value uses the modified
statistic W^2\left(1+\frac{0.5}{n}\right):

W^2=\frac{1}{12n}+\sum\_{i=1}^{n}\left(\Phi\left(z\_{(i)}\right)-\frac{2i-1}{2n}\right)^2

**Shapiro-Francia** (Shapiro & Francia, 1972). The squared correlation
between the sorted data and approximate expected normal order statistics
m_i; the p value uses Royston’s (1993) approximation:

W'=\operatorname{cor}\left(x\_{(i)},m_i\right)^2,\qquad
m_i=\Phi^{-1}\left(\frac{i-3/8}{n+1/4}\right)

**Jarque-Bera.** The robust version (Gel & Gastwirth, 2008), which
replaces the standard deviation by a robust measure of spread J; it
gives the same result as
[`DescTools::JarqueBeraTest()`](https://andrisignorell.github.io/DescTools/reference/JarqueBeraTest.html).
With m_k=\frac{1}{n}\sum\_{i=1}^{n}(x_i-\bar{x})^k:

RJB=\frac{n}{6}\left(\frac{m_3}{J^3}\right)^2+\frac{n}{64}\left(\frac{m_4}{J^4}-3\right)^2,\qquad
J=\sqrt{\frac{\pi}{2}}\\\frac{1}{n}\sum\_{i=1}^{n}\left\|x_i-M\right\|

The p value comes from the \chi^2 distribution with 2 degrees of
freedom. The classic test (Jarque & Bera, 1987) uses
JB=\frac{n}{6}\left(b_1^2+\frac{(b_2-3)^2}{4}\right) with
b_1=m_3/m_2^{3/2} and b_2=m_4/m_2^2.

**Lilliefors** (Lilliefors, 1967). The Kolmogorov-Smirnov statistic
(Kolmogorov, 1933; Smirnov, 1948): the largest distance between the
empirical distribution and the normal distribution with the mean and SD
estimated from the data:

D=\sup_x\left\|F_n(x)-\Phi\left(\frac{x-\bar{x}}{s}\right)\right\|=\max\_{i}\left\\\frac{i}{n}-\Phi\left(z\_{(i)}\right),\\
\Phi\left(z\_{(i)}\right)-\frac{i-1}{n}\right\\

The plain Kolmogorov-Smirnov test takes its p value from the Kolmogorov
distribution, which assumes that the mean and SD are known in advance.
When both are estimated from the same data, that p value is far too
large: in 2,000 samples of 40 normal values it never fell below .05,
where it should in about 5% of them. The function therefore reports only
the Lilliefors p value, which allows for the estimated mean and SD. It
uses the Dallal & Wilkinson (1986) approximation, and Stephens’ (1974)
modified statistic when that approximation gives p\>0.1.

**Pearson \chi^2** (Pearson, 1900). The range is split into k classes
that are equally likely under the fitted normal distribution, so each
has expected count E_j=n/k. With O_j the observed count in class j:

P=\sum\_{j=1}^{k}\frac{(O_j-E_j)^2}{E_j},\qquad
k=\left\lceil2\\n^{2/5}\right\rceil,\qquad df=k-3

k is the number of classes that Moore (1986) recommends. Two degrees of
freedom are subtracted for the estimated mean and SD; the exact p value
lies between those for k-3 and k-1 degrees of freedom (Moore, 1986).

With `file`, the results are also written to a `.log` file and an
`.xlsx` file in which p values \le .05 are highlighted.

## plot_outlier

One dot plot per numeric variable with outliers colored and labeled by
row name. Dashed lines show the center and the two cut-offs. `method`
selects the rule:

| `method` | Outlier when | Center line |
|----|----|----|
| `"mean"` | \left\lvert x_i-\bar{x}\right\rvert\>2s | \bar{x} |
| `"median"` | \left\lvert x_i-M\right\rvert\>2\\\dfrac{MAD}{0.6745}, with MAD=\operatorname{median}\_i\left\lvert x_i-M\right\rvert | M |
| `"boxplot"` | x_i\<Q_1-1.5\\IQR or x_i\>Q_3+1.5\\IQR | M |

Dividing the MAD by 0.6745 \left(=\Phi^{-1}(0.75)\right) makes it
estimate the standard deviation for normal data (Leys et al., 2013). The
mean and SD are pulled towards outliers themselves, so the median and
boxplot rules are more robust. The plots below apply the three rules to
the first 100 cases of the skewed variable.

`skewed`` ``<-`` ``df``$``skewed``[``1``:``100``]`` `[`invisible`](https://rdrr.io/r/base/invisible.html)`(`[`plot_multiplot`](https://sedzinfo.github.io/rwf/reference/plot_multiplot.md)`(``plotlist ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`plot_outlier`](https://sedzinfo.github.io/rwf/reference/plot_outlier.md)`(``df ``=`` ``skewed``, method ``=`` ``"mean"``, title ``=`` ``"mean"``)``,`` `` `[`plot_outlier`](https://sedzinfo.github.io/rwf/reference/plot_outlier.md)`(``df ``=`` ``skewed``, method ``=`` ``"median"``, title ``=`` ``"median"``)``,`` `` `[`plot_outlier`](https://sedzinfo.github.io/rwf/reference/plot_outlier.md)`(``df ``=`` ``skewed``, method ``=`` ``"boxplot"``, title ``=`` ``"boxplot"``)``)``,`` `` cols ``=`` ``3``)``)`

![Dot plot of the first 100 skewed values by observation ID, with dashed
lines at the mean and 2 SD on each side: the 5 values above the upper
line are colored and labeled as
outliers.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_outlier-1.png)![The
same values with the median rule: the lines lie closer together, and 14
values above the upper line are colored and labeled as
outliers.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_outlier-2.png)![The
same values with the boxplot rule: the 5 values above the upper fence
are colored and labeled as
outliers.](EXPLORE_ASSUMPTIONS_files/figure-html/plot_outlier-3.png)![The
three dot plots side by side: mean (5 outliers), median (14 outliers)
and boxplot (5
outliers).](EXPLORE_ASSUMPTIONS_files/figure-html/plot_outlier-4.png)

## outlier_summary

Converts the variable to z-scores and reports the percentage of
non-missing values beyond three cut-offs:

\text{percent}\_c=100\cdot\frac{1}{n}\sum\_{i=1}^{n}\mathbf{1}\left\[\lvert
z_i\rvert\ge c\right\],\qquad c\in\\1.96,\\ 2.58,\\ 3.29\\

For normal data about 100\cdot2\left(1-\Phi(c)\right) percent are
expected: 5%, 1% and 0.1%. Clearly larger percentages point to heavy
tails or outliers (Tabachnick & Fidell, 2013).

[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``df``, ``outlier_summary``)``)``)`

    ##             abs_z_1.96 abs_z_2.58 abs_z_3.29
    ## normal          5.76 %     0.68 %        0 %
    ## skewed             5 %     3.33 %        2 %
    ## heavy_tails     5.67 %     2.33 %     0.67 %

## remove_outliers

Replaces values outside the fences with `NA`. With `probs` =(p_1,p_2):

x_i'=\begin{cases}\text{NA} & x_i\<Q\_{p_1}-1.5\\IQR\\ \text{ or }\\
x_i\>Q\_{p_2}+1.5\\IQR\\ x_i & \text{otherwise}\end{cases}

IQR is always Q\_{0.75}-Q\_{0.25}, whatever `probs` is; with the default
`probs = c(0.25, 0.75)` these are the boxplot fences (Tukey, 1977).

`cleaned`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``df``, ``remove_outliers``)``)`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``missing_before ``=`` `[`colSums`](https://rdrr.io/r/base/colSums.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``df``)``)``,`` `` missing_after ``=`` `[`colSums`](https://rdrr.io/r/base/colSums.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``cleaned``)``)``)`

    ##             missing_before missing_after
    ## normal                   5             7
    ## skewed                   0            18
    ## heavy_tails              0            15

## References

Anderson, T. W., & Darling, D. A. (1952). Asymptotic theory of certain
“goodness of fit” criteria based on stochastic processes. *The Annals of
Mathematical Statistics, 23*(2), 193–212.
<https://doi.org/10.1214/aoms/1177729437>

Dallal, G. E., & Wilkinson, L. (1986). An analytic approximation to the
distribution of Lilliefors’s test statistic for normality. *The American
Statistician, 40*(4), 294–296.
<https://doi.org/10.1080/00031305.1986.10475419>

Gel, Y. R., & Gastwirth, J. L. (2008). A robust modification of the
Jarque-Bera test of normality. *Economics Letters, 99*(1), 30–32.
<https://doi.org/10.1016/j.econlet.2007.05.022>

Jarque, C. M., & Bera, A. K. (1987). A test for normality of
observations and regression residuals. *International Statistical
Review, 55*(2), 163–172. <https://doi.org/10.2307/1403192>

Kolmogorov, A. N. (1933). Sulla determinazione empirica di una legge di
distribuzione. *Giornale dell’Istituto Italiano degli Attuari, 4*,
83–91.

Leys, C., Ley, C., Klein, O., Bernard, P., & Licata, L. (2013).
Detecting outliers: Do not use standard deviation around the mean, use
absolute deviation around the median. *Journal of Experimental Social
Psychology, 49*(4), 764–766.
<https://doi.org/10.1016/j.jesp.2013.03.013>

Lilliefors, H. W. (1967). On the Kolmogorov-Smirnov test for normality
with mean and variance unknown. *Journal of the American Statistical
Association, 62*(318), 399–402.
<https://doi.org/10.1080/01621459.1967.10482916>

Moore, D. S. (1986). Tests of chi-squared type. In R. B. D’Agostino & M.
A. Stephens (Eds.), *Goodness-of-fit techniques* (pp. 63–95). Marcel
Dekker.

Pearson, K. (1900). On the criterion that a given system of deviations
from the probable in the case of a correlated system of variables is
such that it can be reasonably supposed to have arisen from random
sampling. *The London, Edinburgh, and Dublin Philosophical Magazine and
Journal of Science, 50*(302), 157–175.
<https://doi.org/10.1080/14786440009463897>

Royston, P. (1993). A pocket-calculator algorithm for the
Shapiro-Francia test for non-normality: An application to medicine.
*Statistics in Medicine, 12*(2), 181–184.
<https://doi.org/10.1002/sim.4780120209>

Royston, P. (1995). Remark AS R94: A remark on algorithm AS 181: The
W-test for normality. *Journal of the Royal Statistical Society: Series
C (Applied Statistics), 44*(4), 547–551.
<https://doi.org/10.2307/2986146>

Shapiro, S. S., & Francia, R. S. (1972). An approximate analysis of
variance test for normality. *Journal of the American Statistical
Association, 67*(337), 215–216.
<https://doi.org/10.1080/01621459.1972.10481232>

Shapiro, S. S., & Wilk, M. B. (1965). An analysis of variance test for
normality (complete samples). *Biometrika, 52*(3–4), 591–611.
<https://doi.org/10.1093/biomet/52.3-4.591>

Silverman, B. W. (1986). *Density estimation for statistics and data
analysis*. Chapman & Hall.

Smirnov, N. (1948). Table for estimating the goodness of fit of
empirical distributions. *The Annals of Mathematical Statistics, 19*(2),
279–281. <https://doi.org/10.1214/aoms/1177730256>

Stephens, M. A. (1974). EDF statistics for goodness of fit and some
comparisons. *Journal of the American Statistical Association, 69*(347),
730–737. <https://doi.org/10.1080/01621459.1974.10480196>

Stephens, M. A. (1986). Tests based on EDF statistics. In R. B.
D’Agostino & M. A. Stephens (Eds.), *Goodness-of-fit techniques*
(pp. 97–193). Marcel Dekker.

Sturges, H. A. (1926). The choice of a class interval. *Journal of the
American Statistical Association, 21*(153), 65–66.
<https://doi.org/10.1080/01621459.1926.10502161>

Tabachnick, B. G., & Fidell, L. S. (2013). *Using multivariate
statistics* (6th ed.). Pearson.

Tukey, J. W. (1977). *Exploratory data analysis*. Addison-Wesley.

Wilk, M. B., & Gnanadesikan, R. (1968). Probability plotting methods for
the analysis of data. *Biometrika, 55*(1), 1–17.
<https://doi.org/10.1093/biomet/55.1.1>
