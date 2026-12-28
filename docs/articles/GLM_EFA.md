# Exploratory factor analysis

## Description

This shows the output of Exploratory Factor Analysis (EFA) functions
from the package rwf. EFA uncovers the latent structure underlying a set
of observed variables: it identifies groups of variables that share
common variance, which are interpreted as factors. The functions include
loading plots, scree plots, loading tables, residual diagnostics, and a
full EFA report.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_EFA.R)

## Plot Loadings

`plot_loadings` produces a heatmap of the correlations next to bar
charts of the loadings, making it easy to see which variables belong to
which factor and how strongly they load. Two matrix types are available:

- **Structure matrix**: correlations between each variable and each
  factor — shows total association including shared variance between
  factors.
- **Pattern matrix**: unique contribution of each factor to each
  variable after accounting for factor intercorrelations — use this to
  interpret factor meaning in oblique rotation.

Four datasets are shown to illustrate how the plot looks under different
factor structures:

1.  `mtcars` — a real dataset with a moderate two-factor structure.
2.  A simulated dataset with two clear, well-separated factors (high
    within-factor correlations ~0.8, low cross-factor correlations
    ~0.1).
3.  A simulated dataset where only one factor has strong internal
    correlations — tests asymmetric structure detection.
4.  A near-identity correlation matrix (all correlations ~0.01) — no
    real factor structure; loadings should be near zero.

[`set.seed()`](https://rdrr.io/r/base/Random.html) makes the simulated
data repeatable, and the names of the factors too: psych starts the
rotation from random positions, so `PA1` and `PA2` can swap from run to
run.

``` r
set.seed(1)
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
plot_loadings(model=model,matrix_type="structure")
```

![Heatmap of the correlations of the 11 mtcars variables next to stacked
bars of their structure loadings on the two factors, PA1 and
PA2.](GLM_EFA_files/figure-html/plot_loadings-1.png)![Structure loadings
of the mtcars variables in one panel for each factor, colored from green
for negative to purple for positive
loadings.](GLM_EFA_files/figure-html/plot_loadings-2.png)

``` r
plot_loadings(model=model,matrix_type="pattern")
```

![The heatmap of the mtcars correlations next to stacked bars of their
pattern loadings on PA1 and
PA2.](GLM_EFA_files/figure-html/plot_loadings-3.png)![Pattern loadings
of the mtcars variables in one panel for each factor, colored from green
for negative to purple for positive
loadings.](GLM_EFA_files/figure-html/plot_loadings-4.png)

``` r
cm<-matrix(c(1,.8,.8,.1,.1,.1,
             .8,1,.8,.1,.1,.1,
             .8,.8,1,.1,.1,.1,
             .1,.1,.1,1,.8,.8,
             .1,.1,.1,.8,1,.8,
             .1,.1,.1,.8,.8,1),
           ncol=6,nrow=6)
df1<-generate_correlation_matrix(cm,nrows=10000)
model1<-psych::fa(df1,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
plot_loadings(model=model1,matrix_type="pattern",base_size=10)
```

![Heatmap of simulated correlations with two blocks of 0.8, for X1 to X3
and X4 to X6, next to bars showing that each block loads on its own
factor.](GLM_EFA_files/figure-html/plot_loadings-5.png)![Pattern
loadings in one panel for each factor: X1 to X3 load about 0.9 on one
factor, X4 to X6 on the other, and the cross-loadings are near
0.](GLM_EFA_files/figure-html/plot_loadings-6.png)

``` r
cm<-matrix(c(1,.1,.1,.1,.1,.1,
             .1,1,.1,.1,.1,.1,
             .1,.1,1,.1,.1,.1,
             .1,.1,.1,1,.8,.8,
             .1,.1,.1,.8,1,.8,
             .1,.1,.1,.8,.8,1),
           ncol=6,nrow=6)
df1<-generate_correlation_matrix(cm,nrows=10000)
model2<-psych::fa(df1,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
plot_loadings(model=model2,matrix_type="pattern",base_size=10)
```

![Heatmap of simulated correlations where only X4 to X6 correlate highly
(0.8), next to bars: X4 to X6 load highly on one factor and X1 to X3
weakly on the
other.](GLM_EFA_files/figure-html/plot_loadings-7.png)![Pattern loadings
in one panel for each factor: X4 to X6 load about 0.9 on one factor, X1
to X3 between 0.27 and 0.36 on the
other.](GLM_EFA_files/figure-html/plot_loadings-8.png)

``` r
cm<-matrix(c(1,.01,.01,.01,.01,.01,
             .01,1,.01,.01,.01,.01,
             .01,.01,1,.01,.01,.01,
             .01,.01,.01,1,.01,.01,
             .01,.01,.01,.01,1,.01,
             .01,.01,.01,.01,.01,1),
           ncol=6,nrow=6)
df1<-generate_correlation_matrix(cm,nrows=10000)
model3<-psych::fa(df1,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
plot_loadings(model=model3,matrix_type="pattern",base_size=10)
```

![Heatmap of simulated correlations that are all near 0, next to bars of
loadings that are all
small.](GLM_EFA_files/figure-html/plot_loadings-9.png)![Pattern loadings
in one panel for each factor: all are small, the largest is
0.18.](GLM_EFA_files/figure-html/plot_loadings-10.png)

## Plot Scree

A scree plot shows eigenvalues (the amount of variance each factor
explains) in descending order. It is used to decide how many factors to
retain. The conventional rule is to keep factors whose eigenvalue
exceeds 1 (Kaiser criterion) or to look for the “elbow” — the point
where the curve flattens out.

`plot_scree` plots the eigenvalues of the correlation matrix with two
lines: the top one at 1 (Kaiser criterion) and the bottom one at 0.7
(Jolliffe criterion). The note in the corner gives the number of
eigenvalues above each line, the number of factors each criterion
suggests. Parallel analysis, which compares the eigenvalues with those
of random data of the same size, is part of [Report EFA](#report-efa).

``` r
plot_scree(df=mtcars,title="",base_size=15)
```

![Scree plot of the 11 eigenvalues of mtcars: 6.6 and 2.6, then a sharp
drop to 0.6 and values near 0, with two above both the line at 1 and the
line at 0.7.](GLM_EFA_files/figure-html/plot_scree-1.png)

## Model Loadings

`model_loadings` returns the factor loading matrix as a formatted table.
The `cut` argument suppresses loadings below a threshold so only
meaningful loadings are shown — this makes factor interpretation
cleaner. The `sort` argument reorders variables so that items loading on
the same factor appear together.

Three calls demonstrate the options:

- `cut = NULL`: pattern matrix, with the cut set to the smallest loading
  that is significant for the sample size (Hair et al., 2010). Hair’s
  table starts at 50 cases, with .75, and `model_loadings` uses .75 for
  smaller samples too, such as the 32 cars of `mtcars`.
- `cut = 0.4`: only loadings ≥ 0.4 shown, structure matrix — a common
  threshold for “meaningful” loadings in applied research.
- `cut = 0.4, matrix_type = "all"`: the pattern matrix and below it the
  structure matrix, unsorted.

Loadings below the cut are `NA`, so the table stays numeric.

``` r
set.seed(1)
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
model_loadings(model=model,cut=NULL,matrix_type="pattern")
```

    ##       Matrix variable   PA2  PA1
    ## qsec Pattern     qsec -0.92   NA
    ## hp   Pattern       hp  0.89   NA
    ## carb Pattern     carb  0.85   NA
    ## vs   Pattern       vs -0.80   NA
    ## cyl  Pattern      cyl    NA   NA
    ## mpg  Pattern      mpg    NA   NA
    ## am   Pattern       am    NA 0.93
    ## gear Pattern     gear    NA 0.93
    ## drat Pattern     drat    NA 0.78
    ## wt   Pattern       wt    NA   NA
    ## disp Pattern     disp    NA   NA

``` r
model_loadings(model=model,cut=0.4,matrix_type="structure")
```

    ##         Matrix variable   PA2   PA1
    ## hp   Structure       hp  0.93    NA
    ## cyl  Structure      cyl  0.85 -0.68
    ## vs   Structure       vs -0.83    NA
    ## qsec Structure     qsec -0.82    NA
    ## carb Structure     carb  0.78    NA
    ## mpg  Structure      mpg -0.76  0.72
    ## am   Structure       am    NA  0.89
    ## gear Structure     gear    NA  0.87
    ## drat Structure     drat    NA  0.83
    ## wt   Structure       wt  0.61 -0.81
    ## disp Structure     disp  0.75 -0.77

``` r
model_loadings(model=model,cut=0.4,matrix_type="all",sort=FALSE)
```

    ##       Matrix variable   PA2   PA1
    ## 1    Pattern      mpg -0.61  0.55
    ## 2    Pattern      cyl  0.71 -0.48
    ## 3    Pattern     disp  0.58 -0.60
    ## 4    Pattern       hp  0.89    NA
    ## 5    Pattern     drat    NA  0.78
    ## 6    Pattern       wt  0.42 -0.70
    ## 7    Pattern     qsec -0.92    NA
    ## 8    Pattern       vs -0.80    NA
    ## 9    Pattern       am    NA  0.93
    ## 10   Pattern     gear    NA  0.93
    ## 11   Pattern     carb  0.85    NA
    ## 12 Structure      mpg -0.76  0.72
    ## 13 Structure      cyl  0.85 -0.68
    ## 14 Structure     disp  0.75 -0.77
    ## 15 Structure       hp  0.93    NA
    ## 16 Structure     drat    NA  0.83
    ## 17 Structure       wt  0.61 -0.81
    ## 18 Structure     qsec -0.82    NA
    ## 19 Structure       vs -0.83    NA
    ## 20 Structure       am    NA  0.89
    ## 21 Structure     gear    NA  0.87
    ## 22 Structure     carb  0.78    NA

## Compute Residual

Residuals in EFA are the differences between the observed correlation
matrix and the correlation matrix reproduced by the factor model. A
good-fitting model produces small residuals.

`compute_residual_stats` takes the m=p(p-1)/2 residuals r^\*\_{ij} above
the diagonal, for p variables, and returns their root mean squared
residual (RMSR), the number of absolute residuals above 0.05 and their
proportion; the 0.05 is fixed:

RMSR=\sqrt{\frac{1}{m}\sum\_{i\<j}r^{\*2}\_{ij}},\qquad
n\_{large}=\sum\_{i\<j}\mathbf{1}\left\[\left\lvert
r^\*\_{ij}\right\rvert\>0.05\right\],\qquad
\text{proportion}=\frac{n\_{large}}{m}

A low RMSR (typically \< 0.05) and few large residuals indicate that the
factor model adequately reproduces the observed correlations. If more
than half of the residuals are above 0.05 (the `critical` column), the
model may not fit well.

``` r
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
compute_residual_stats(model)
```

    ##                       residual_statistics       value critical                              formula
    ## 1              Root Mean Squared Residual  0.04419293       NA              sqrt(mean(residuals^2))
    ## 2     Number of absolute residuals > 0.05 13.00000000       NA                  abs(residuals)>0.05
    ## 3 Proportion of absolute residuals > 0.05  0.23636364      0.5 numberLargeResiduals/nrow(residuals)

## Report EFA

`report_efa` reports a model that
[`psych::fa()`](https://rdrr.io/pkg/psych/man/fa.html) or
[`psych::principal()`](https://rdrr.io/pkg/psych/man/principal.html) has
fitted: it doesn’t fit one itself. It takes the model and the data and
brings the steps above together with tests of the data, parallel
analysis, checks of each item, the reliability of each factor and the
fit indices. It returns a list of tables and plots. With `file`, it also
writes the tables to an Excel file, with help comments on every sheet,
and the plots to a PDF file. The plots are returned in `plots` and are
not printed.

The example fits two factors to simulated data with a known two-factor
structure (the same 6×6 correlation matrix used in the Plot Loadings
section), so the report should find the two factors cleanly. Parallel
analysis uses random data, so
[`set.seed()`](https://rdrr.io/r/base/Random.html) makes the results
repeatable. On Linux and macOS, where psych simulates on several cores,
it works only after `RNGkind("L'Ecuyer-CMRG")`; `RNGkind("default")`
then goes back to R’s usual generator. The random eigenvalues
(`fa_random` and `pc_random`) still differ between Windows and the other
two systems.

``` r
RNGkind("L'Ecuyer-CMRG")
set.seed(12345)
cm <- matrix(
  c(
    1, .8, .8, .1, .1, .1,
    .8, 1, .8, .1, .1, .1,
    .8, .8, 1, .1, .1, .1,
    .1, .1, .1, 1, .8, .8,
    .1, .1, .1, .8, 1, .8,
    .1, .1, .1, .8, .8, 1
  ),
  ncol = 6, nrow = 6
)
df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
model <- psych::fa(r = df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
result <- report_efa(model = model, df = df1)
RNGkind("default")
names(result)
```

    ##  [1] "correlations"                        "npobs"                               "residual_stats"                      "residual_pairs"                      "determinant_test"                   
    ##  [6] "bartlett_test"                       "kmo_test"                            "fit_index"                           "item_checks"                         "communalities"                      
    ## [11] "eigenvalues"                         "sample_size"                         "reliability"                         "score_adequacy"                      "call"                               
    ## [16] "plots"                               "loadings"                            "factor_correlations"                 "parallel_analysis"                   "instruction_loading_critical_values"
    ## [21] "weights"

### Are the data fit for factor analysis?

``` r
result$sample_size
```

    ##       n complete_cases harmonic_n items factors n_per_item missing_percent mean_communality
    ## 1 10000          10000      10000     6       2   1666.667               0        0.8006473

``` r
result$determinant_test
```

    ##   determinant above_critical
    ## 1  0.01053605           TRUE

``` r
result$bartlett_test
```

    ##   x_squared[bartlett] df[bartlett] p[bartlett]
    ## 1            45512.07           15           0

``` r
result$kmo_test
```

    ##    Overall_MSA       MSA Kaiser_1974
    ## X1   0.7684726 0.7629995    Middling
    ## X2   0.7684726 0.7710683    Middling
    ## X3   0.7684726 0.7710355    Middling
    ## X4   0.7684726 0.7692520    Middling
    ## X5   0.7684726 0.7698987    Middling
    ## X6   0.7684726 0.7666846    Middling

- **`sample_size`**: the number of cases, the cases per item and the
  mean communality; the higher the communalities, the smaller the sample
  a solution needs (MacCallum et al., 1999).
- **`determinant_test`**: the determinant of the correlation matrix
  should be above 0.00001; lower values point to multicollinearity.
- **`bartlett_test`**: Bartlett’s test that all correlations are 0; a
  significant result means there is something to factor.
- **`kmo_test`**: the Kaiser-Meyer-Olkin measure of sampling adequacy
  (MSA), overall and for each item, with Kaiser’s (1974) labels, from
  Unacceptable (below .5) to Marvelous (.9 or more).

### How many factors?

``` r
result$eigenvalues
```

    ##   number  e.values proportion cumulative       values
    ## 1      1 2.8927285 0.48212141  0.4821214  2.693305765
    ## 2      2 2.3099962 0.38499937  0.8671208  2.110577966
    ## 3      3 0.2054390 0.03423983  0.9013606  0.004413883
    ## 4      4 0.2002377 0.03337295  0.9347336  0.001356974
    ## 5      5 0.1986497 0.03310828  0.9678418 -0.001558261
    ## 6      6 0.1929489 0.03215815  1.0000000 -0.004699082

``` r
result$parallel_analysis
```

    ## $eigenvalues
    ##   number fa_observed    fa_random pc_observed pc_random
    ## 1      1   2.2718660  0.465955091   2.8927285 1.0454742
    ## 2      2   1.6881325  0.028273639   2.3099962 1.0239055
    ## 3      3  -0.4047505  0.016333856   0.2054390 1.0084901
    ## 4      4  -0.4075276  0.005811692   0.2002377 0.9978736
    ## 5      5  -0.4344909 -0.004466996   0.1986497 0.9897355
    ## 6      6  -0.4414130 -0.013806904   0.1929489 0.9816307
    ## 
    ## $factors
    ## [1] 2
    ## 
    ## $components
    ## [1] 2
    ## 
    ## $fm
    ## [1] "pa"

``` r
result$plots$plot_scree
```

![Scree plot of the six eigenvalues of the simulated data: two are above
2 and the other four are near 0.2, below the lines at 1 and
0.7.](GLM_EFA_files/figure-html/report_efa_factors-1.png)

``` r
result$plots$plot_parallel_analysis
```

![Parallel analysis plot of the eigenvalues of the data and of random
data, for factors and components: the first two eigenvalues of the data
are above those of random data, the others
below.](GLM_EFA_files/figure-html/report_efa_factors-2.png)

- **`eigenvalues`**: the eigenvalues of the correlation matrix
  (`e.values`), the share of the variance each one explains and the
  cumulative share, and the eigenvalues of the model (`values`).
- **`parallel_analysis`**: Horn’s (1965) parallel analysis keeps the
  factors and components whose eigenvalue in the data is above the 95th
  percentile of the eigenvalues of random data of the same size. Here it
  suggests 2 factors, as do the Kaiser and Jolliffe lines of the scree
  plot.

### Loadings and items

``` r
result$loadings
```

    ##       Matrix variable       PA2       PA1               type row.names.model.Vaccounted.
    ## 1    Pattern       X6 0.9000000 0.0000000               <NA>                        <NA>
    ## 2    Pattern       X4 0.8900000 0.0000000               <NA>                        <NA>
    ## 3    Pattern       X5 0.8900000 0.0000000               <NA>                        <NA>
    ## 4    Pattern       X1 0.0000000 0.9000000               <NA>                        <NA>
    ## 5    Pattern       X2 0.0000000 0.8900000               <NA>                        <NA>
    ## 6    Pattern       X3 0.0000000 0.8900000               <NA>                        <NA>
    ## 7  Structure       X6 0.9000000 0.1100000               <NA>                        <NA>
    ## 8  Structure       X4 0.8900000 0.1100000               <NA>                        <NA>
    ## 9  Structure       X5 0.8900000 0.1100000               <NA>                        <NA>
    ## 10 Structure       X1 0.1100000 0.9000000               <NA>                        <NA>
    ## 11 Structure       X2 0.1100000 0.8900000               <NA>                        <NA>
    ## 12 Structure       X3 0.1100000 0.8900000               <NA>                        <NA>
    ## 13      <NA>     <NA> 2.4034998 2.4003839 variance accounted                 SS loadings
    ## 14      <NA>     <NA> 0.4005833 0.4000640 variance accounted              Proportion Var
    ## 15      <NA>     <NA> 0.4005833 0.8006473 variance accounted              Cumulative Var
    ## 16      <NA>     <NA> 0.5003243 0.4996757 variance accounted        Proportion Explained
    ## 17      <NA>     <NA> 0.5003243 1.0000000 variance accounted       Cumulative Proportion

``` r
result$factor_correlations
```

    ##           PA2       PA1
    ## PA2 1.0000000 0.1212948
    ## PA1 0.1212948 1.0000000

``` r
result$plots$plot_loadings_pattern
```

![Heatmap of the correlations of the six variables next to bar charts of
their pattern loadings: X1 to X3 load about 0.9 on one factor and X4 to
X6 about 0.9 on the
other.](GLM_EFA_files/figure-html/report_efa_loadings-1.png)

``` r
result$item_checks
```

    ##    primary_factor primary_loading secondary_factor secondary_loading salient_loadings cross_loading no_salient_loading communality heywood largest_residual largest_residual_with
    ## X1            PA1       0.8987482              PA2     -0.0010704548                1         FALSE              FALSE   0.8075161   FALSE    -0.0023665768                    X4
    ## X2            PA1       0.8924883              PA2      0.0005322182                1         FALSE              FALSE   0.7966509   FALSE     0.0009860426                    X5
    ## X3            PA1       0.8922430              PA2      0.0005612715                1         FALSE              FALSE   0.7962194   FALSE     0.0027656398                    X4
    ## X4            PA2       0.8943949              PA1      0.0004654934                1         FALSE              FALSE   0.8000435   FALSE     0.0027656398                    X3
    ## X5            PA2       0.8941953              PA1      0.0001352121                1         FALSE              FALSE   0.7996145   FALSE    -0.0012994575                    X3
    ## X6            PA2       0.8966429              PA1     -0.0005955253                1         FALSE              FALSE   0.8038393   FALSE     0.0020502294                    X1

``` r
result$residual_pairs
```

    ## [1] item_1     item_2     observed   reproduced residual  
    ## <0 rows> (or 0-length row.names)

``` r
result$reliability
```

    ##   factor items     alpha     omega item_names
    ## 1    PA2     3 0.9236108 0.9235646 X4, X5, X6
    ## 2    PA1     3 0.9231461 0.9231024 X1, X2, X3

- **`loadings`**: the pattern and structure loadings, and below them the
  variance each factor accounts for. `cut` (0 by default) leaves smaller
  loadings empty.
- **`factor_correlations`**: the correlations between the factors of an
  oblique rotation.
- **`item_checks`**: for each item, its largest (primary) and second
  largest loading, the number of salient loadings, whether it loads on
  several factors or on none, its communality, whether it is a Heywood
  case (communality of .995 or more) and its largest residual
  correlation. With the default `cut = 0`, a loading is salient when it
  reaches the critical loading for the sample size (Hair et al., 2010).
- **`residual_pairs`**: the item pairs whose residual correlation is
  above 0.05 in absolute value, none here.
- **`reliability`**: the standardized alpha and the omega of the items
  assigned to each factor.

### Fit and factor scores

``` r
result$residual_stats
```

    ##                       residual_statistics       value critical                              formula
    ## 1              Root Mean Squared Residual 0.001235258       NA              sqrt(mean(residuals^2))
    ## 2     Number of absolute residuals > 0.05 0.000000000       NA                  abs(residuals)>0.05
    ## 3 Proportion of absolute residuals > 0.05 0.000000000      0.5 numberLargeResiduals/nrow(residuals)

``` r
result$fit_index
```

    ##       n x_squared[model] df[model]  p[model]       RMSEA lower      upper confidence         RMS        CRMS       TLI       CFI       BIC     SABIC      EBIC    ESABIC       fit   fit.off
    ## 1 10000         5.787979         4 0.2155515 0.006685019     0 0.01763766        0.9 0.001235258 0.002392067 0.9998526 0.9999607 -31.05338 -18.34197 -36.61248 -23.90107 0.9827894 0.9999942

``` r
result$score_adequacy
```

    ##   factor correlation        r2 minimum_correlation adequate
    ## 1    PA2   0.9595575 0.9207505           0.8415011     TRUE
    ## 2    PA1   0.9593456 0.9203439           0.8406878     TRUE

- **`residual_stats`**: the output of
  [`compute_residual_stats()`](https://sedzinfo.github.io/rwf/reference/compute_residual_stats.md).
- **`fit_index`**: the model chi-square test, RMSEA with its confidence
  interval, RMS, CRMS, TLI, CFI, BIC and others, as `psych` computes
  them.
- **`score_adequacy`**: how well factor scores can stand for each
  factor: the correlation of the scores with the factor, its square, and
  the minimum correlation between two sets of scores that fit equally
  well (Guttman, 1955); a correlation of .90 or more is marked adequate.

The list also holds the observed, reproduced and residual correlations
(`correlations`), the number of cases behind each correlation (`npobs`),
the communalities, the critical loadings for each sample size, the
factor score weights and the call that fitted the model. The help page
of `report_efa` gives the formulas.

## References

Guttman, L. (1955). The determinacy of factor score matrices with
implications for five other basic problems of common-factor theory.
*British Journal of Statistical Psychology, 8*(2), 65–81.
<https://doi.org/10.1111/j.2044-8317.1955.tb00321.x>

Hair, J. F., Black, W. C., Babin, B. J., & Anderson, R. E. (2010).
*Multivariate data analysis* (7th ed.). Pearson.

Horn, J. L. (1965). A rationale and test for the number of factors in
factor analysis. *Psychometrika, 30*(2), 179–185.
<https://doi.org/10.1007/BF02289447>

Kaiser, H. F. (1974). An index of factorial simplicity. *Psychometrika,
39*(1), 31–36. <https://doi.org/10.1007/BF02291575>

MacCallum, R. C., Widaman, K. F., Zhang, S., & Hong, S. (1999). Sample
size in factor analysis. *Psychological Methods, 4*(1), 84–99.
<https://doi.org/10.1037/1082-989X.4.1.84>
