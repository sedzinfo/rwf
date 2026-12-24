# Compute parallel analysis

Compares the eigenvalues of the correlation matrix of a psych EFA model
with those of random data of the same size, to suggest how many factors
and components to keep.

## Usage

``` r
compute_parallel_analysis(model, n_obs = model$n.obs, n_iter = 20)
```

## Arguments

- model:

  psych EFA model

- n_obs:

  number of cases the correlations come from

- n_iter:

  number of random data sets

## Value

list of the eigenvalues of the data and of the random data
(`eigenvalues`), the suggested number of factors (`factors`) and
components (`components`), and the extraction method of the factor
eigenvalues (`fm`)

## Details

Horn's (1965) parallel analysis, computed by
[`psych::fa.parallel()`](https://rdrr.io/pkg/psych/man/fa.parallel.html)
on the correlation matrix \\R\\ of the model, so that it uses the same
correlations as the model (Pearson, polychoric or other). For
components, \\\lambda_j\\ is the \\j\\th eigenvalue of \\R\\; for
factors, it is the \\j\\th eigenvalue of \\R\\ with the communalities of
a one-factor solution in its diagonal, extracted with the method of the
model (minres when psych cannot use it). The same eigenvalues are
computed for `n_iter` matrices of random normal data with \\N\\ rows and
\\p\\ columns, and \\\lambda^{random}\_j\\ is their 95th percentile. The
suggested number of factors (or components) \\k\\ is the number of
leading ones for which \$\$\lambda_j \> \lambda^{random}\_j, \quad j =
1, \ldots, k\$\$ The random data change from run to run: call
[`set.seed()`](https://rdrr.io/r/base/Random.html) first to repeat the
results (on Linux and macOS, where psych simulates on several cores,
also `RNGkind("L'Ecuyer-CMRG")`). With large samples, the random
eigenvalues come close to their limits, and parallel analysis tends to
suggest more factors.

## Examples

``` r
model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
compute_parallel_analysis(model = model)
#> $eigenvalues
#>    number fa_observed   fa_random pc_observed pc_random
#> 1       1  6.30271788  1.66400156  6.60840025 2.4000634
#> 2       2  1.99094869  0.91898539  2.65046789 1.7970997
#> 3       3  0.19953591  0.64723073  0.62719727 1.5820304
#> 4       4  0.04283995  0.49447280  0.26959744 1.4109556
#> 5       5 -0.06366855  0.29370230  0.22345110 1.2219324
#> 6       6 -0.11356808  0.15748091  0.21159612 1.0403199
#> 7       7 -0.14973394 -0.04108661  0.13526199 0.8654888
#> 8       8 -0.31108851 -0.15689701  0.12290143 0.7314791
#> 9       9 -0.43061117 -0.27666607  0.07704665 0.5818393
#> 10     10 -0.55344934 -0.41862190  0.05203544 0.4473985
#> 11     11 -0.61120381 -0.56187867  0.02204441 0.3343713
#> 
#> $factors
#> [1] 2
#> 
#> $components
#> [1] 2
#> 
#> $fm
#> [1] "minres"
#> 
```
