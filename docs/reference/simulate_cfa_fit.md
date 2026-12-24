# Simulate CFA model fit across sample sizes

Fits a confirmatory factor analysis (CFA) model to one simulated data
set for each sample size and returns the fit indices of each fit.

## Usage

``` r
simulate_cfa_fit(
  model_sim = NULL,
  model = NULL,
  df = NULL,
  minnobs = 50,
  maxnobs = 1000,
  stepping = 10,
  file = NULL,
  w = 10,
  h = 10
)
```

## Arguments

- model_sim:

  lavaan model string with fixed coefficients, such as
  `"F =~ 1*x1 + 0.8*x2"`, from which the data are generated; give it or
  `df`

- model:

  lavaan model string with free coefficients, such as `"F =~ x1 + x2"`:
  the CFA model fitted at each sample size

- df:

  data frame of observed data, from whose means and covariance matrix
  the data are simulated; give it or `model_sim`

- minnobs:

  smallest sample size

- maxnobs:

  largest sample size

- stepping:

  step between sample sizes

- file:

  output filename, without extension, for the PDF of the plots and the
  Excel file of the fit indices; when NULL, no files are written

- w:

  width of the PDF in inches

- h:

  height of the PDF in inches

## Value

list of two elements: a data frame with one row per sample size and one
column per lavaan fit index (`[[1]]`), and a list of ggplot scatter
plots of each fit index against the sample size (`[[2]]`)

## Details

Each sample size gets one simulated data set and one fit, so the curve
of an index against the sample size also shows sampling noise: it is not
an average over replications, and no power is computed. The data are
generated in one of two ways:

- from `model_sim`:
  [`lavaan::simulateData()`](https://rdrr.io/pkg/lavaan/man/simulateData.html)
  draws multivariate normal data from its population parameters, with
  uncorrelated factors unless `model_sim` gives their covariances;

- from `df`:
  [`simulate_correlation_from_sample`](https://sedzinfo.github.io/rwf/reference/simulate_correlation_from_sample.md)
  draws multivariate normal data with the means and the pairwise
  covariance matrix of `df`. No rows of `df` are resampled, so its
  non-normality is lost.

The fits run in parallel through `future.apply`, with as many workers as
the machine has cores.

## Examples

``` r
file <- file.path(tempdir(), "report")
model_sim <- "LATENT =~ 1*X1 + 0.5*X2 + 1.5*X3 + 1.5*X4 + X5"
model <- "LATENT =~ X1 + X2 + X3 + X4 + X5"
# from known population parameters
result <- simulate_cfa_fit(
  model_sim = model_sim, model = model,
  minnobs = 50, maxnobs = 1000, stepping = 100, file = file
)











































plot_multiplot(plotlist = result[[2]][1:2], cols = 2)

# from the means and covariance matrix of observed data
df <- lavaan::simulateData(
  model = model_sim, model.type = "cfa",
  return.type = "data.frame", sample.nobs = 1000
)
result <- simulate_cfa_fit(
  model = model, df = df,
  minnobs = 50, maxnobs = 500, stepping = 150
)









































result[[1]][, c("observations", "cfi", "rmsea")]
#>   observations    cfi    rmsea
#> 1           50 0.9998 0.007409
#> 2          200 0.9868 0.068165
#> 3          350 0.9922 0.047166
#> 4          500 0.9994 0.014572
```
