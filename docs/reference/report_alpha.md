# Report Cronbach's alpha for one or more scales

Computes Cronbach's alpha and item statistics for one or more scales
with [`psych::alpha()`](https://rdrr.io/pkg/psych/man/alpha.html).

## Usage

``` r
report_alpha(
  df,
  key = NULL,
  questions = NULL,
  reverse = NULL,
  mini = NULL,
  maxi = NULL,
  file = NULL,
  ...
)
```

## Arguments

- df:

  data frame with the item columns

- key:

  named list of scales, each a character vector of item column names,
  such as `list(f1 = c("X1", "X2", "X3"))`; `NULL` makes all columns one
  scale named `"dimension"`

- questions:

  named list like `key` with the question text of each item, added to
  the item names in the output; `NULL` uses the column names only

- reverse:

  named list like `key` with 1 (keep) or -1 (reverse) for each item,
  passed to
  [`psych::reverse.code()`](https://rdrr.io/pkg/psych/man/reverse.code.html);
  `NULL` reverses no item

- mini:

  lowest possible rating, used to reverse items; `NULL` uses the lowest
  rating each item has in the data

- maxi:

  highest possible rating, used to reverse items; `NULL` uses the
  highest rating each item has in the data

- file:

  output filename, without extension, of a workbook with the sheets
  total statistics, bootstrap (with `n.iter > 1`), item statistics, if
  dropped and call; `NULL` writes no file

- ...:

  arguments passed to
  [`psych::alpha()`](https://rdrr.io/pkg/psych/man/alpha.html), such as
  `cumulative`, `n.iter` (the number of bootstrap samples) or
  `check.keys`

## Value

list of `result_total` (the statistics, Kaiser criterion and alpha class
of each scale, with the bootstrap percentiles when `n.iter > 1`),
`result_boot` (the statistics of each bootstrap sample, one row per
sample; empty without `n.iter > 1`), `result_item_statistics` (the
statistics and answer frequencies of each item) and `result_dropped`
(the scale statistics with each item left out)

## Details

Cronbach's alpha of \\k\\ items with covariance matrix \\C\\ is
\$\$\alpha = \frac{k}{k - 1}\left(1 -
\frac{\mathrm{tr}(C)}{\sum\_{j}\sum\_{l} C\_{jl}}\right)\$\$ Items can
be reversed with
[`psych::reverse.code()`](https://rdrr.io/pkg/psych/man/reverse.code.html)
first. With `n.iter > 1` in `...`,
[`psych::alpha()`](https://rdrr.io/pkg/psych/man/alpha.html) draws
`n.iter` bootstrap samples, and the total statistics get the 2.5th, 50th
and 97.5th percentiles of their alphas: a 95% percentile interval and
its median. Scales with fewer than two items are skipped. The Kaiser
criterion is the number of eigenvalues of the item correlation matrix
above 1. Each scale is classified by its alpha after George and Mallery
(2003): Excellent .90 or more, Good .80 to .90, Acceptable .70 to .80,
Questionable .60 to .70, Poor .50 to .60 and Unacceptable below .50; an
alpha on a boundary gets the higher class. In the workbook, red marks
alphas below .70, the lowest Acceptable alpha, and, on the if dropped
sheet, an alpha without the item that is higher than the alpha of the
scale.

## References

George, D., & Mallery, P. (2003). SPSS for Windows step by step: A
simple guide and reference. 11.0 update (4th ed.). Allyn & Bacon.

## Examples

``` r
# psych::alpha bootstraps (n.iter) with parallel::mclapply, which set.seed() alone
# cannot make reproducible; on a single core the results depend only on the seed
op <- options(mc.cores = 1)
set.seed(12345)
df <- data.frame(matrix(.5, ncol = 6, nrow = 6))
correlation_matrix <- as.matrix(df)
diag(correlation_matrix) <- 1
df <- round(generate_correlation_matrix(correlation_matrix = correlation_matrix, nrows = 1000), 0) + 5
key <- list(
  f1 = c("X1", "X2", "X3"),
  f2 = c("X4", "X5", "X6")
)
reverse <- list(
  f1 = c(1, 1, 1),
  f2 = c(1, 1, 1)
)
report_alpha(df = df, key = key, cumulative = TRUE, n.iter = 1)
#>   |                                                                                                                                                                                                      |                                                                                                                                                                                              |   0%  |                                                                                                                                                                                                      |==============================================================================================================================================================================================| 100%
#> $result_total
#>   dimension items kaiser_criterion raw_alpha std_alpha g6(smc) average_r   s/n     ase  mean    sd median_r alpha_criterion
#> 1        f1     3                1    0.7248    0.7246  0.6381    0.4673 2.632 0.01506 15.07 2.520   0.4513      Acceptable
#> 2        f2     3                1    0.7094    0.7093  0.6203    0.4486 2.440 0.01592 14.97 2.439   0.4452      Acceptable
#> 
#> $result_boot
#> data frame with 0 columns and 0 rows
#> 
#> $result_item_statistics
#>   dimension question scale_alpha    n  raw_r  std_r  r_cor r_drop  mean    sd     1     2     3     4     5     6     7     8     9 miss
#> 1        f1       X1      0.7248 1000 0.7837 0.7887 0.6078 0.5192 5.014 1.024 0.001 0.002 0.067 0.225 0.387 0.257 0.057 0.004 0.000    0
#> 2        f1       X2      0.7248 1000 0.8117 0.8108 0.6596 0.5606 5.035 1.049 0.000 0.010 0.053 0.234 0.372 0.262 0.065 0.003 0.001    0
#> 3        f1       X3      0.7248 1000 0.8136 0.8097 0.6570 0.5583 5.025 1.065 0.000 0.004 0.066 0.229 0.393 0.231 0.064 0.013 0.000    0
#> 4        f2       X4      0.7094 1000 0.7820 0.7833 0.5985 0.5053 4.988 1.017    NA 0.006 0.053 0.254 0.389 0.236 0.056 0.006    NA    0
#> 5        f2       X5      0.7094 1000 0.7983 0.7966 0.6300 0.5297 5.018 1.030    NA 0.006 0.052 0.246 0.388 0.235 0.068 0.005    NA    0
#> 6        f2       X6      0.7094 1000 0.8053 0.8058 0.6504 0.5467 4.961 1.020    NA 0.008 0.060 0.243 0.403 0.231 0.048 0.007    NA    0
#> 
#> $result_dropped
#>   dimension question scale_alpha raw_alpha std_alpha g6(smc) average_r   s/n alpha se var_r  med_r
#> 1        f1       X1      0.7248    0.6683    0.6684  0.5019    0.5019 2.015  0.02097    NA 0.5019
#> 2        f1       X2      0.7248    0.6190    0.6194  0.4486    0.4486 1.627  0.02407    NA 0.4486
#> 3        f1       X3      0.7248    0.6218    0.6220  0.4513    0.4513 1.645  0.02391    NA 0.4513
#> 4        f2       X4      0.7094    0.6460    0.6460  0.4771    0.4771 1.825  0.02239    NA 0.4771
#> 5        f2       X5      0.7094    0.6161    0.6161  0.4452    0.4452 1.605  0.02428    NA 0.4452
#> 6        f2       X6      0.7094    0.5949    0.5950  0.4234    0.4234 1.469  0.02562    NA 0.4234
#> 
report_alpha(df = df, key = key, reverse = reverse, check.keys = FALSE, n.iter = 2)
#>   |                                                                                                                                                                                                      |                                                                                                                                                                                              |   0%  |                                                                                                                                                                                                      |==============================================================================================================================================================================================| 100%
#> $result_total
#>   dimension items kaiser_criterion raw_alpha std_alpha g6(smc) average_r   s/n     ase  mean     sd median_r boot_ci_2_5% boot_ci_50% boot_ci_97_5% alpha_criterion
#> 1        f1     3                1    0.7248    0.7246  0.6381    0.4673 2.632 0.01506 5.025 0.8402   0.4513       0.7257      0.7378        0.7500      Acceptable
#> 2        f2     3                1    0.7094    0.7093  0.6203    0.4486 2.440 0.01592 4.989 0.8131   0.4452       0.7046      0.7144        0.7242      Acceptable
#> 
#> $result_boot
#>   dimension items kaiser_criterion raw_alpha std_alpha g6(smc) average_r   s/n    ase unidim goodfit    var_r median_r
#> 1        f1     3                1    0.7506    0.7503  0.6701    0.5004 3.004 0.1863 0.8319  0.9938 0.002319   0.5038
#> 2        f1     3                1    0.7251    0.7248  0.6412    0.4674 2.633 0.2268 0.8001  0.9922 0.003353   0.4496
#> 3        f2     3                1    0.7247    0.7246  0.6392    0.4673 2.631 0.2272 0.8011  0.9959 0.001771   0.4730
#> 4        f2     3                1    0.7041    0.7040  0.6145    0.4422 2.378 0.2623 0.7756  0.9978 0.001035   0.4312
#> 
#> $result_item_statistics
#>   dimension question scale_alpha    n  raw_r  std_r  r_cor r_drop  mean    sd     1     2     3     4     5     6     7     8     9 miss
#> 1        f1       X1      0.7248 1000 0.7837 0.7887 0.6078 0.5192 5.014 1.024 0.001 0.002 0.067 0.225 0.387 0.257 0.057 0.004 0.000    0
#> 2        f1       X2      0.7248 1000 0.8117 0.8108 0.6596 0.5606 5.035 1.049 0.000 0.010 0.053 0.234 0.372 0.262 0.065 0.003 0.001    0
#> 3        f1       X3      0.7248 1000 0.8136 0.8097 0.6570 0.5583 5.025 1.065 0.000 0.004 0.066 0.229 0.393 0.231 0.064 0.013 0.000    0
#> 4        f2       X4      0.7094 1000 0.7820 0.7833 0.5985 0.5053 4.988 1.017    NA 0.006 0.053 0.254 0.389 0.236 0.056 0.006    NA    0
#> 5        f2       X5      0.7094 1000 0.7983 0.7966 0.6300 0.5297 5.018 1.030    NA 0.006 0.052 0.246 0.388 0.235 0.068 0.005    NA    0
#> 6        f2       X6      0.7094 1000 0.8053 0.8058 0.6504 0.5467 4.961 1.020    NA 0.008 0.060 0.243 0.403 0.231 0.048 0.007    NA    0
#> 
#> $result_dropped
#>   dimension question scale_alpha raw_alpha std_alpha g6(smc) average_r   s/n alpha se var_r  med_r
#> 1        f1       X1      0.7248    0.6683    0.6684  0.5019    0.5019 2.015  0.02097    NA 0.5019
#> 2        f1       X2      0.7248    0.6190    0.6194  0.4486    0.4486 1.627  0.02407    NA 0.4486
#> 3        f1       X3      0.7248    0.6218    0.6220  0.4513    0.4513 1.645  0.02391    NA 0.4513
#> 4        f2       X4      0.7094    0.6460    0.6460  0.4771    0.4771 1.825  0.02239    NA 0.4771
#> 5        f2       X5      0.7094    0.6161    0.6161  0.4452    0.4452 1.605  0.02428    NA 0.4452
#> 6        f2       X6      0.7094    0.5949    0.5950  0.4234    0.4234 1.469  0.02562    NA 0.4234
#> 
report_alpha(
  df = df, key = key, check.keys = FALSE, n.iter = 2,
  file = file.path(tempdir(), "alpha")
)
#>   |                                                                                                                                                                                                      |                                                                                                                                                                                              |   0%  |                                                                                                                                                                                                      |==============================================================================================================================================================================================| 100%
#> $result_total
#>   dimension items kaiser_criterion raw_alpha std_alpha g6(smc) average_r   s/n     ase  mean     sd median_r boot_ci_2_5% boot_ci_50% boot_ci_97_5% alpha_criterion
#> 1        f1     3                1    0.7248    0.7246  0.6381    0.4673 2.632 0.01506 5.025 0.8402   0.4513       0.7246      0.7363        0.7481      Acceptable
#> 2        f2     3                1    0.7094    0.7093  0.6203    0.4486 2.440 0.01592 4.989 0.8131   0.4452       0.6824      0.7062        0.7301      Acceptable
#> 
#> $result_boot
#>   dimension items kaiser_criterion raw_alpha std_alpha g6(smc) average_r   s/n    ase unidim goodfit     var_r median_r
#> 1        f1     3                1    0.7487    0.7487  0.6669    0.4982 2.979 0.1895 0.8308  0.9965 0.0013391   0.4979
#> 2        f1     3                1    0.7240    0.7239  0.6372    0.4663 2.621 0.2275 0.8009  0.9979 0.0008828   0.4513
#> 3        f2     3                1    0.6811    0.6814  0.5902    0.4162 2.139 0.3058 0.7454  0.9961 0.0020201   0.3938
#> 4        f2     3                1    0.7313    0.7311  0.6466    0.4754 2.718 0.2163 0.8092  0.9958 0.0017342   0.4690
#> 
#> $result_item_statistics
#>   dimension question scale_alpha    n  raw_r  std_r  r_cor r_drop  mean    sd     1     2     3     4     5     6     7     8     9 miss
#> 1        f1       X1      0.7248 1000 0.7837 0.7887 0.6078 0.5192 5.014 1.024 0.001 0.002 0.067 0.225 0.387 0.257 0.057 0.004 0.000    0
#> 2        f1       X2      0.7248 1000 0.8117 0.8108 0.6596 0.5606 5.035 1.049 0.000 0.010 0.053 0.234 0.372 0.262 0.065 0.003 0.001    0
#> 3        f1       X3      0.7248 1000 0.8136 0.8097 0.6570 0.5583 5.025 1.065 0.000 0.004 0.066 0.229 0.393 0.231 0.064 0.013 0.000    0
#> 4        f2       X4      0.7094 1000 0.7820 0.7833 0.5985 0.5053 4.988 1.017    NA 0.006 0.053 0.254 0.389 0.236 0.056 0.006    NA    0
#> 5        f2       X5      0.7094 1000 0.7983 0.7966 0.6300 0.5297 5.018 1.030    NA 0.006 0.052 0.246 0.388 0.235 0.068 0.005    NA    0
#> 6        f2       X6      0.7094 1000 0.8053 0.8058 0.6504 0.5467 4.961 1.020    NA 0.008 0.060 0.243 0.403 0.231 0.048 0.007    NA    0
#> 
#> $result_dropped
#>   dimension question scale_alpha raw_alpha std_alpha g6(smc) average_r   s/n alpha se var_r  med_r
#> 1        f1       X1      0.7248    0.6683    0.6684  0.5019    0.5019 2.015  0.02097    NA 0.5019
#> 2        f1       X2      0.7248    0.6190    0.6194  0.4486    0.4486 1.627  0.02407    NA 0.4486
#> 3        f1       X3      0.7248    0.6218    0.6220  0.4513    0.4513 1.645  0.02391    NA 0.4513
#> 4        f2       X4      0.7094    0.6460    0.6460  0.4771    0.4771 1.825  0.02239    NA 0.4771
#> 5        f2       X5      0.7094    0.6161    0.6161  0.4452    0.4452 1.605  0.02428    NA 0.4452
#> 6        f2       X6      0.7094    0.5949    0.5950  0.4234    0.4234 1.469  0.02562    NA 0.4234
#> 
options(op)
```
