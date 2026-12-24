# Tabulate pattern and structure loadings

Tabulates the pattern or structure loadings of a psych EFA model,
leaving loadings below the cut point empty.

## Usage

``` r
model_loadings(model, cut = NULL, matrix_type = "pattern", sort = TRUE, ...)
```

## Arguments

- model:

  psych EFA model

- cut:

  cut point for loadings; when NULL, the critical loading for the sample
  size (see
  [`compute_critical_loading`](https://sedzinfo.github.io/rwf/reference/compute_critical_loading.md))

- matrix_type:

  "pattern", "structure" or "all"

- sort:

  when TRUE, sorts the items as
  [`psych::fa.sort`](https://rdrr.io/pkg/psych/man/fa.sort.html) does

- ...:

  arguments passed to psych::fa.sort

## Value

data frame with the matrix type, the variable and one column per factor;
loadings below `cut` are NA, so the table stays numeric

## Note

Pattern matrix: the unique effect of each factor on the item, with the
other factors held constant (regression weights). Use it to decide which
factor an item belongs to. Values can exceed 1 when factors are strongly
correlated.  
Structure matrix: the correlation of each item with each factor (the
pattern matrix multiplied by the factor correlations, `model$Phi`).  
Both are computed after rotation. With an orthogonal rotation (e.g.
varimax) the factors are uncorrelated and the two matrices are
identical.

## Examples

``` r
model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
model_loadings(model = model, cut = NULL, matrix_type = "pattern")
#>       Matrix variable   PA2  PA1
#> qsec Pattern     qsec -0.92   NA
#> hp   Pattern       hp  0.89   NA
#> carb Pattern     carb  0.85   NA
#> vs   Pattern       vs -0.80   NA
#> cyl  Pattern      cyl    NA   NA
#> mpg  Pattern      mpg    NA   NA
#> am   Pattern       am    NA 0.93
#> gear Pattern     gear    NA 0.93
#> drat Pattern     drat    NA 0.78
#> wt   Pattern       wt    NA   NA
#> disp Pattern     disp    NA   NA
model_loadings(model = model, cut = 0.4, matrix_type = "structure")
#>         Matrix variable   PA2   PA1
#> hp   Structure       hp  0.93    NA
#> cyl  Structure      cyl  0.85 -0.68
#> vs   Structure       vs -0.83    NA
#> qsec Structure     qsec -0.82    NA
#> carb Structure     carb  0.78    NA
#> mpg  Structure      mpg -0.76  0.72
#> am   Structure       am    NA  0.89
#> gear Structure     gear    NA  0.87
#> drat Structure     drat    NA  0.83
#> wt   Structure       wt  0.61 -0.81
#> disp Structure     disp  0.75 -0.77
model_loadings(model = model, cut = 0.4, matrix_type = "all", sort = FALSE)
#>       Matrix variable   PA2   PA1
#> 1    Pattern      mpg -0.61  0.55
#> 2    Pattern      cyl  0.71 -0.48
#> 3    Pattern     disp  0.58 -0.60
#> 4    Pattern       hp  0.89    NA
#> 5    Pattern     drat    NA  0.78
#> 6    Pattern       wt  0.42 -0.70
#> 7    Pattern     qsec -0.92    NA
#> 8    Pattern       vs -0.80    NA
#> 9    Pattern       am    NA  0.93
#> 10   Pattern     gear    NA  0.93
#> 11   Pattern     carb  0.85    NA
#> 12 Structure      mpg -0.76  0.72
#> 13 Structure      cyl  0.85 -0.68
#> 14 Structure     disp  0.75 -0.77
#> 15 Structure       hp  0.93    NA
#> 16 Structure     drat    NA  0.83
#> 17 Structure       wt  0.61 -0.81
#> 18 Structure     qsec -0.82    NA
#> 19 Structure       vs -0.83    NA
#> 20 Structure       am    NA  0.89
#> 21 Structure     gear    NA  0.87
#> 22 Structure     carb  0.78    NA
```
