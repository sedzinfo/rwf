# Residuals for matrices

Computes the root mean squared residual and the number and proportion of
absolute residuals greater than 0.05. It accepts either a psych EFA
model or two correlation or covariance matrices to compare.

## Usage

``` r
compute_residual_stats(model, data = NULL)
```

## Arguments

- model:

  psych EFA model. It has to be a correlation or covariance matrix if
  data is not NULL

- data:

  correlation or covariance matrix

## Value

data frame with the root mean squared residual and the number and
proportion of absolute residuals above 0.05, with their formulas

## Examples

``` r
model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
compute_residual_stats(model)
#>                       residual_statistics       value critical                              formula
#> 1              Root Mean Squared Residual  0.04419293       NA              sqrt(mean(residuals^2))
#> 2     Number of absolute residuals > 0.05 13.00000000       NA                  abs(residuals)>0.05
#> 3 Proportion of absolute residuals > 0.05  0.23636364      0.5 numberLargeResiduals/nrow(residuals)
```
