# Autocorrelation, autocovariance, and partial autocorrelation plot

Produces a faceted ggplot2 chart showing the autocorrelation function
(ACF), autocovariance function, and partial autocorrelation function
(PACF) of a time series in stacked panels. The ACF and PACF panels
include dashed lines at \\\pm 1.96/\sqrt{n}\\, the approximate 95%
bounds for white noise drawn by
[`stats::plot.acf`](https://rdrr.io/r/stats/plot.acf.html); values
outside them suggest autocorrelation at that lag. Lags are counted in
observations: from 0 for the ACF and autocovariance, from 1 for the
PACF. Missing values are excluded via `na.action = stats::na.exclude`.

## Usage

``` r
plot_acf(df, lag.max = length(df), base_size = 10, title = "")
```

## Arguments

- df:

  A `ts` object containing the time series to analyze.

- lag.max:

  Integer. Maximum number of lags to compute. Default is `length(df)`,
  which gives all possible lags.

- base_size:

  Base font size passed to
  [`theme_bw()`](https://ggplot2.tidyverse.org/reference/ggtheme.html).
  Default is `10`.

- title:

  Character string used as the plot title. Default is `""`.

## Value

A `ggplot` object with three free-scale facets:

- Correlation:

  Autocorrelation function — measures linear dependence between the
  series and its own lagged values.

- Covariance:

  Autocovariance function — the un-normalized version of the ACF.

- Partial.Correlation:

  Partial autocorrelation function — correlation at each lag after
  removing the effect of shorter lags, useful for identifying AR model
  order.

Each facet has a black line at 0. The Correlation and
Partial.Correlation facets also have dashed blue lines at \\\pm
1.96/\sqrt{n}\\, where \\n\\ is the number of observations used; the
autocovariance has no such bounds.

## Examples

``` r
ts_data <- ts(UKDriverDeaths, start = 1969, end = 1984, frequency = 12)
plot_acf(df = ts_data, base_size = 20)
```
