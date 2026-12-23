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

`plot_loadings` produces a heatmap of factor loadings, making it easy to
see which variables belong to which factor and how strongly they load.
Two matrix types are available:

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

`model``<-``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``mtcars``,nfactors``=``2``,rotate``=``"oblimin"``,fm``=``"pa"``,oblique.scores``=``TRUE``)`` `[`plot_loadings`](https://sedzinfo.github.io/rwf/reference/plot_loadings.md)`(``model``=``model``,matrix_type``=``"structure"``)`

![Heatmap of the correlations of the 11 mtcars variables next to stacked
bars of their structure loadings on the two factors, PA1 and
PA2.](GLM_EFA_files/figure-html/plot_loadings-1.png)![Structure loadings
of the mtcars variables in one panel for each factor, colored from
purple for negative to green for positive
loadings.](GLM_EFA_files/figure-html/plot_loadings-2.png)

[`plot_loadings`](https://sedzinfo.github.io/rwf/reference/plot_loadings.md)`(``model``=``model``,matrix_type``=``"pattern"``)`

![The heatmap of the mtcars correlations next to stacked bars of their
pattern loadings on PA1 and
PA2.](GLM_EFA_files/figure-html/plot_loadings-3.png)![Pattern loadings
of the mtcars variables in one panel for each factor, colored from
purple for negative to green for positive
loadings.](GLM_EFA_files/figure-html/plot_loadings-4.png)

`cm``<-`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``.8``,``.8``,``.1``,``.1``,``.1``,`` `` ``.8``,``1``,``.8``,``.1``,``.1``,``.1``,`` `` ``.8``,``.8``,``1``,``.1``,``.1``,``.1``,`` `` ``.1``,``.1``,``.1``,``1``,``.8``,``.8``,`` `` ``.1``,``.1``,``.1``,``.8``,``1``,``.8``,`` `` ``.1``,``.1``,``.1``,``.8``,``.8``,``1``)``,`` `` ncol``=``6``,nrow``=``6``)`` ``df1``<-`[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``cm``,nrows``=``10000``)`` ``model1``<-``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``df1``,nfactors``=``2``,rotate``=``"oblimin"``,fm``=``"pa"``,oblique.scores``=``TRUE``)`` `[`plot_loadings`](https://sedzinfo.github.io/rwf/reference/plot_loadings.md)`(``model``=``model1``,matrix_type``=``"pattern"``,base_size``=``10``)`

![Heatmap of simulated correlations with two blocks of 0.8, for X1 to X3
and X4 to X6, next to bars showing that each block loads on its own
factor.](GLM_EFA_files/figure-html/plot_loadings-5.png)![Pattern
loadings in one panel for each factor: X1 to X3 load about 0.9 on one
factor, X4 to X6 on the other, and the cross-loadings are near
0.](GLM_EFA_files/figure-html/plot_loadings-6.png)

`cm``<-`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``.1``,``.1``,``.1``,``.1``,``.1``,`` `` ``.1``,``1``,``.1``,``.1``,``.1``,``.1``,`` `` ``.1``,``.1``,``1``,``.1``,``.1``,``.1``,`` `` ``.1``,``.1``,``.1``,``1``,``.8``,``.8``,`` `` ``.1``,``.1``,``.1``,``.8``,``1``,``.8``,`` `` ``.1``,``.1``,``.1``,``.8``,``.8``,``1``)``,`` `` ncol``=``6``,nrow``=``6``)`` ``df1``<-`[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``cm``,nrows``=``10000``)`` ``model2``<-``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``df1``,nfactors``=``2``,rotate``=``"oblimin"``,fm``=``"pa"``,oblique.scores``=``TRUE``)`` `[`plot_loadings`](https://sedzinfo.github.io/rwf/reference/plot_loadings.md)`(``model``=``model2``,matrix_type``=``"pattern"``,base_size``=``10``)`

![Heatmap of simulated correlations where only X4 to X6 correlate highly
(0.8), next to bars: X4 to X6 load highly on one factor and X1 to X3
weakly on the
other.](GLM_EFA_files/figure-html/plot_loadings-7.png)![Pattern loadings
in one panel for each factor: X4 to X6 load about 0.9 on one factor, X1
to X3 about 0.3 on the
other.](GLM_EFA_files/figure-html/plot_loadings-8.png)

`cm``<-`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``.01``,``.01``,``.01``,``.01``,``.01``,`` `` ``.01``,``1``,``.01``,``.01``,``.01``,``.01``,`` `` ``.01``,``.01``,``1``,``.01``,``.01``,``.01``,`` `` ``.01``,``.01``,``.01``,``1``,``.01``,``.01``,`` `` ``.01``,``.01``,``.01``,``.01``,``1``,``.01``,`` `` ``.01``,``.01``,``.01``,``.01``,``.01``,``1``)``,`` `` ncol``=``6``,nrow``=``6``)`` ``df1``<-`[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``cm``,nrows``=``10000``)`` ``model3``<-``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``df1``,nfactors``=``2``,rotate``=``"oblimin"``,fm``=``"pa"``,oblique.scores``=``TRUE``)`` `[`plot_loadings`](https://sedzinfo.github.io/rwf/reference/plot_loadings.md)`(``model``=``model3``,matrix_type``=``"pattern"``,base_size``=``10``)`

![Heatmap of simulated correlations that are all near 0, next to bars of
loadings that are all
small.](GLM_EFA_files/figure-html/plot_loadings-9.png)![Pattern loadings
in one panel for each factor: all are near 0, below about
0.25.](GLM_EFA_files/figure-html/plot_loadings-10.png)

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

[`plot_scree`](https://sedzinfo.github.io/rwf/reference/plot_scree.md)`(``df``=``mtcars``,title``=``""``,base_size``=``15``)`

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

`model``<-``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``mtcars``,nfactors``=``2``,rotate``=``"oblimin"``,fm``=``"pa"``,oblique.scores``=``TRUE``)`` `[`model_loadings`](https://sedzinfo.github.io/rwf/reference/model_loadings.md)`(``model``=``model``,cut``=``NULL``,matrix_type``=``"pattern"``)`

    ##       Matrix variable   PA2  PA1
    ## qsec Pattern     qsec -0.92     
    ## hp   Pattern       hp  0.89     
    ## carb Pattern     carb  0.85     
    ## vs   Pattern       vs  -0.8     
    ## cyl  Pattern      cyl           
    ## mpg  Pattern      mpg           
    ## am   Pattern       am       0.93
    ## gear Pattern     gear       0.93
    ## drat Pattern     drat       0.78
    ## wt   Pattern       wt           
    ## disp Pattern     disp

[`model_loadings`](https://sedzinfo.github.io/rwf/reference/model_loadings.md)`(``model``=``model``,cut``=``0.4``,matrix_type``=``"structure"``)`

    ##         Matrix variable   PA2   PA1
    ## hp   Structure       hp  0.93      
    ## cyl  Structure      cyl  0.85 -0.68
    ## vs   Structure       vs -0.83      
    ## qsec Structure     qsec -0.82      
    ## carb Structure     carb  0.78      
    ## mpg  Structure      mpg -0.76  0.72
    ## am   Structure       am        0.89
    ## gear Structure     gear        0.87
    ## drat Structure     drat        0.83
    ## wt   Structure       wt  0.61 -0.81
    ## disp Structure     disp  0.75 -0.77

[`model_loadings`](https://sedzinfo.github.io/rwf/reference/model_loadings.md)`(``model``=``model``,cut``=``0.4``,matrix_type``=``"all"``,sort``=``FALSE``)`

    ##       Matrix variable   PA2   PA1
    ## 1    Pattern      mpg -0.61  0.55
    ## 2    Pattern      cyl  0.71 -0.48
    ## 3    Pattern     disp  0.58  -0.6
    ## 4    Pattern       hp  0.89      
    ## 5    Pattern     drat        0.78
    ## 6    Pattern       wt  0.42  -0.7
    ## 7    Pattern     qsec -0.92      
    ## 8    Pattern       vs  -0.8      
    ## 9    Pattern       am        0.93
    ## 10   Pattern     gear        0.93
    ## 11   Pattern     carb  0.85      
    ## 12 Structure      mpg -0.76  0.72
    ## 13 Structure      cyl  0.85 -0.68
    ## 14 Structure     disp  0.75 -0.77
    ## 15 Structure       hp  0.93      
    ## 16 Structure     drat        0.83
    ## 17 Structure       wt  0.61 -0.81
    ## 18 Structure     qsec -0.82      
    ## 19 Structure       vs -0.83      
    ## 20 Structure       am        0.89
    ## 21 Structure     gear        0.87
    ## 22 Structure     carb  0.78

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

`model``<-``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``mtcars``,nfactors``=``2``,rotate``=``"oblimin"``,fm``=``"pa"``,oblique.scores``=``TRUE``)`` `[`compute_residual_stats`](https://sedzinfo.github.io/rwf/reference/compute_residual_stats.md)`(``model``)`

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
repeatable.

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``12345``)`` ``cm`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`` `` `[`c`](https://rdrr.io/r/base/c.html)`(`` `` ``1``, ``.8``, ``.8``, ``.1``, ``.1``, ``.1``,`` `` ``.8``, ``1``, ``.8``, ``.1``, ``.1``, ``.1``,`` `` ``.8``, ``.8``, ``1``, ``.1``, ``.1``, ``.1``,`` `` ``.1``, ``.1``, ``.1``, ``1``, ``.8``, ``.8``,`` `` ``.1``, ``.1``, ``.1``, ``.8``, ``1``, ``.8``,`` `` ``.1``, ``.1``, ``.1``, ``.8``, ``.8``, ``1`` `` ``)``,`` `` ncol ``=`` ``6``, nrow ``=`` ``6`` ``)`` ``df1`` ``<-`` `[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``correlation_matrix ``=`` ``cm``, nrows ``=`` ``10000``)`` ``model`` ``<-`` ``psych``::`[`fa`](https://rdrr.io/pkg/psych/man/fa.html)`(``r ``=`` ``df1``, nfactors ``=`` ``2``, rotate ``=`` ``"oblimin"``, fm ``=`` ``"pa"``, oblique.scores ``=`` ``TRUE``)`` ``result`` ``<-`` `[`report_efa`](https://sedzinfo.github.io/rwf/reference/report_efa.md)`(``model ``=`` ``model``, df ``=`` ``df1``)`` `[`names`](https://rdrr.io/r/base/names.html)`(``result``)`

    ##  [1] "correlations"                        "npobs"                               "residual_stats"                      "residual_pairs"                      "determinant_test"                   
    ##  [6] "bartlett_test"                       "kmo_test"                            "fit_index"                           "item_checks"                         "communalities"                      
    ## [11] "eigenvalues"                         "sample_size"                         "reliability"                         "score_adequacy"                      "call"                               
    ## [16] "plots"                               "loadings"                            "factor_correlations"                 "parallel_analysis"                   "instruction_loading_critical_values"
    ## [21] "weights"

### Are the data fit for factor analysis?

`result``$``sample_size`

    ##       n complete_cases harmonic_n items factors n_per_item missing_percent mean_communality
    ## 1 10000          10000      10000     6       2   1666.667               0        0.7973412

`result``$``determinant_test`

    ##   determinant above_critical
    ## 1  0.01119993           TRUE

`result``$``bartlett_test`

    ##   x_squared[bartlett] df[bartlett] p[bartlett]
    ## 1            44901.26           15           0

`result``$``kmo_test`

    ##    Overall_MSA       MSA Kaiser_1974
    ## X1   0.7680817 0.7694398    Middling
    ## X2   0.7680817 0.7692829    Middling
    ## X3   0.7680817 0.7653098    Middling
    ## X4   0.7680817 0.7732105    Middling
    ## X5   0.7680817 0.7656733    Middling
    ## X6   0.7680817 0.7656827    Middling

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

`result``$``eigenvalues`

    ##   number  e.values proportion cumulative        values
    ## 1      1 2.8870686 0.48117810  0.4811781  2.6843458697
    ## 2      2 2.3024339 0.38373898  0.8649171  2.0997012992
    ## 3      3 0.2057256 0.03428760  0.8992047  0.0003841490
    ## 4      4 0.2052980 0.03421633  0.9334210  0.0002072667
    ## 5      5 0.2010499 0.03350831  0.9669293 -0.0003306415
    ## 6      6 0.1984241 0.03307069  1.0000000 -0.0007545502

`result``$``parallel_analysis`

    ## $eigenvalues
    ##   number fa_observed    fa_random pc_observed pc_random
    ## 1      1   2.2651406  0.450840728   2.8870686 1.0393716
    ## 2      2   1.6793897  0.027235245   2.3024339 1.0227691
    ## 3      3  -0.4003329  0.017107928   0.2057256 1.0103771
    ## 4      4  -0.4066925  0.005899709   0.2052980 1.0019180
    ## 5      5  -0.4355337 -0.003129356   0.2010499 0.9864319
    ## 6      6  -0.4369059 -0.014734099   0.1984241 0.9751688
    ## 
    ## $factors
    ## [1] 2
    ## 
    ## $components
    ## [1] 2
    ## 
    ## $fm
    ## [1] "pa"

`result``$``plots``$``plot_scree`

![Scree plot of the six eigenvalues of the simulated data: two are above
2 and the other four are near 0.2, below the lines at 1 and
0.7.](GLM_EFA_files/figure-html/report_efa_factors-1.png)

`result``$``plots``$``plot_parallel_analysis`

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

`result``$``loadings`

    ##       Matrix variable       PA2       PA1               type row.names.model.Vaccounted.
    ## 1    Pattern       X5 0.9000000 0.0000000               <NA>                        <NA>
    ## 2    Pattern       X6 0.9000000 0.0000000               <NA>                        <NA>
    ## 3    Pattern       X4 0.8900000 0.0000000               <NA>                        <NA>
    ## 4    Pattern       X1 0.0000000 0.8900000               <NA>                        <NA>
    ## 5    Pattern       X2 0.0000000 0.8900000               <NA>                        <NA>
    ## 6    Pattern       X3 0.0000000 0.8900000               <NA>                        <NA>
    ## 7  Structure       X5 0.9000000 0.1100000               <NA>                        <NA>
    ## 8  Structure       X6 0.9000000 0.1100000               <NA>                        <NA>
    ## 9  Structure       X4 0.8900000 0.1100000               <NA>                        <NA>
    ## 10 Structure       X1 0.1100000 0.8900000               <NA>                        <NA>
    ## 11 Structure       X2 0.1100000 0.8900000               <NA>                        <NA>
    ## 12 Structure       X3 0.1100000 0.8900000               <NA>                        <NA>
    ## 13      <NA>     <NA> 2.3937010 2.3903462 variance accounted                 SS loadings
    ## 14      <NA>     <NA> 0.3989502 0.3983910 variance accounted              Proportion Var
    ## 15      <NA>     <NA> 0.3989502 0.7973412 variance accounted              Cumulative Var
    ## 16      <NA>     <NA> 0.5003506 0.4996494 variance accounted        Proportion Explained
    ## 17      <NA>     <NA> 0.5003506 1.0000000 variance accounted       Cumulative Proportion

`result``$``factor_correlations`

    ##           PA2       PA1
    ## PA2 1.0000000 0.1222026
    ## PA1 0.1222026 1.0000000

`result``$``plots``$``plot_loadings_pattern`

![Heatmap of the correlations of the six variables next to bar charts of
their pattern loadings: X1 to X3 load about 0.9 on one factor and X4 to
X6 about 0.9 on the
other.](GLM_EFA_files/figure-html/report_efa_loadings-1.png)

`result``$``item_checks`

    ##    primary_factor primary_loading secondary_factor secondary_loading salient_loadings cross_loading no_salient_loading communality heywood largest_residual largest_residual_with
    ## X1            PA1       0.8914849              PA2     -2.351459e-04                1         FALSE              FALSE   0.7946941   FALSE    -0.0002647011                    X6
    ## X2            PA1       0.8916939              PA2     -2.222655e-03                1         FALSE              FALSE   0.7946386   FALSE     0.0001970933                    X4
    ## X3            PA1       0.8946952              PA2      2.442187e-03                1         FALSE              FALSE   0.8010196   FALSE     0.0003551711                    X6
    ## X4            PA2       0.8892194              PA1      1.151665e-03                1         FALSE              FALSE   0.7909627   FALSE    -0.0002246705                    X3
    ## X5            PA2       0.8952422              PA1     -2.137686e-05                1         FALSE              FALSE   0.8014539   FALSE     0.0002363479                    X1
    ## X6            PA2       0.8952763              PA1     -1.108457e-03                1         FALSE              FALSE   0.8012783   FALSE     0.0003551711                    X3

`result``$``residual_pairs`

    ## [1] item_1     item_2     observed   reproduced residual  
    ## <0 rows> (or 0-length row.names)

`result``$``reliability`

    ##   factor items     alpha     omega item_names
    ## 1    PA2     3 0.9221554 0.9221109 X4, X5, X6
    ## 2    PA1     3 0.9216603 0.9216177 X1, X2, X3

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

`result``$``residual_stats`

    ##                       residual_statistics        value critical                              formula
    ## 1              Root Mean Squared Residual 0.0001644781       NA              sqrt(mean(residuals^2))
    ## 2     Number of absolute residuals > 0.05 0.0000000000       NA                  abs(residuals)>0.05
    ## 3 Proportion of absolute residuals > 0.05 0.0000000000      0.5 numberLargeResiduals/nrow(residuals)

`result``$``fit_index`

    ##       n x_squared[model] df[model]  p[model] RMSEA lower upper confidence          RMS         CRMS      TLI CFI       BIC     SABIC     EBIC    ESABIC       fit   fit.off
    ## 1 10000       0.09699726         4 0.9988613     0     0     0        0.9 0.0001644781 0.0003185104 1.000326   1 -36.74436 -24.03295 -36.8373 -24.12589 0.9821367 0.9999999

`result``$``score_adequacy`

    ##   factor correlation        r2 minimum_correlation adequate
    ## 1    PA2   0.9587798 0.9192587           0.8385173     TRUE
    ## 2    PA1   0.9584974 0.9187172           0.8374345     TRUE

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
