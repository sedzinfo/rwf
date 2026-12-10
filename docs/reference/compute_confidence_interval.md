# Compute confidence interval

Computes the half-width of the 95% confidence interval of the mean, from
the normal distribution.

## Usage

``` r
compute_confidence_interval(vector)
```

## Arguments

- vector:

  vector

## Value

half-width of the 95% confidence interval, 1.96 times the standard error

## Examples

``` r
set.seed(1)
vector <- rnorm(1000)
compute_confidence_interval(vector)
#> [1] 0.06414357
```
